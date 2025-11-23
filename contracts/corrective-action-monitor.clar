;; title: corrective-action-monitor
;; version: 1.0.0
;; summary: Performance management platform for bus operator corrective action plans
;; description: Document improvement plans, track progress, ensure compliance, and support operator performance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-plan-not-active (err u105))
(define-constant err-milestone-not-found (err u106))
(define-constant err-already-completed (err u107))

;; Action plan statuses
(define-constant status-active u1)
(define-constant status-in-progress u2)
(define-constant status-completed u3)
(define-constant status-verified u4)

;; Data Variables
(define-data-var plan-counter uint u0)
(define-data-var milestone-counter uint u0)

;; Data Maps

;; Action Plans
(define-map action-plans
  { plan-id: uint }
  {
    operator-id: principal,
    description: (string-ascii 500),
    created-by: principal,
    created-at: uint,
    status: uint,
    total-milestones: uint,
    completed-milestones: uint,
    verified-at: (optional uint),
    verified-by: (optional principal)
  }
)

;; Milestones for each action plan
(define-map plan-milestones
  { plan-id: uint, milestone-id: uint }
  {
    description: (string-ascii 300),
    deadline: uint,
    completed: bool,
    completed-at: (optional uint),
    completed-by: (optional principal),
    notes: (optional (string-ascii 200))
  }
)

;; Operator's active plans (reverse lookup)
(define-map operator-plans
  { operator-id: principal }
  { active-plan-id: (optional uint), total-plans: uint }
)

;; Plan compliance tracking
(define-map compliance-records
  { plan-id: uint }
  {
    compliance-percentage: uint,
    last-updated: uint,
    on-track: bool
  }
)

;; Public Functions

;; Create a new corrective action plan for an operator
(define-public (create-action-plan (operator-id principal) (description (string-ascii 500)))
  (let
    (
      (new-plan-id (+ (var-get plan-counter) u1))
      (current-time block-height)
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    ;; Create the action plan
    (map-set action-plans
      { plan-id: new-plan-id }
      {
        operator-id: operator-id,
        description: description,
        created-by: tx-sender,
        created-at: current-time,
        status: status-active,
        total-milestones: u0,
        completed-milestones: u0,
        verified-at: none,
        verified-by: none
      }
    )
    
    ;; Update operator's plan record
    (let
      (
        (operator-record (default-to
          { active-plan-id: none, total-plans: u0 }
          (map-get? operator-plans { operator-id: operator-id })
        ))
      )
      (map-set operator-plans
        { operator-id: operator-id }
        {
          active-plan-id: (some new-plan-id),
          total-plans: (+ (get total-plans operator-record) u1)
        }
      )
    )
    
    ;; Initialize compliance record
    (map-set compliance-records
      { plan-id: new-plan-id }
      {
        compliance-percentage: u0,
        last-updated: current-time,
        on-track: true
      }
    )
    
    ;; Update counter
    (var-set plan-counter new-plan-id)
    (ok new-plan-id)
  )
)

;; Add a milestone to an action plan
(define-public (add-milestone (plan-id uint) (description (string-ascii 300)) (deadline uint))
  (let
    (
      (plan (unwrap! (map-get? action-plans { plan-id: plan-id }) err-not-found))
      (new-milestone-id (+ (get total-milestones plan) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (or (is-eq (get status plan) status-active) (is-eq (get status plan) status-in-progress)) err-plan-not-active)
    
    ;; Create milestone
    (map-set plan-milestones
      { plan-id: plan-id, milestone-id: new-milestone-id }
      {
        description: description,
        deadline: deadline,
        completed: false,
        completed-at: none,
        completed-by: none,
        notes: none
      }
    )
    
    ;; Update plan with new milestone count
    (map-set action-plans
      { plan-id: plan-id }
      (merge plan { total-milestones: new-milestone-id, status: status-in-progress })
    )
    
    ;; Update compliance
    (try! (update-compliance plan-id))
    
    (ok new-milestone-id)
  )
)

;; Complete a milestone
(define-public (complete-milestone (plan-id uint) (milestone-id uint) (notes (optional (string-ascii 200))))
  (let
    (
      (plan (unwrap! (map-get? action-plans { plan-id: plan-id }) err-not-found))
      (milestone (unwrap! (map-get? plan-milestones { plan-id: plan-id, milestone-id: milestone-id }) err-milestone-not-found))
      (current-time block-height)
    )
    (asserts! (or (is-eq tx-sender (get operator-id plan)) (is-eq tx-sender contract-owner)) err-unauthorized)
    (asserts! (not (get completed milestone)) err-already-completed)
    
    ;; Mark milestone as completed
    (map-set plan-milestones
      { plan-id: plan-id, milestone-id: milestone-id }
      (merge milestone {
        completed: true,
        completed-at: (some current-time),
        completed-by: (some tx-sender),
        notes: notes
      })
    )
    
    ;; Update plan completion count
    (map-set action-plans
      { plan-id: plan-id }
      (merge plan { completed-milestones: (+ (get completed-milestones plan) u1) })
    )
    
    ;; Update compliance
    (try! (update-compliance plan-id))
    
    ;; Check if all milestones are completed
    (if (is-eq (+ (get completed-milestones plan) u1) (get total-milestones plan))
      (begin
        (map-set action-plans
          { plan-id: plan-id }
          (merge plan { status: status-completed, completed-milestones: (+ (get completed-milestones plan) u1) })
        )
        (ok true)
      )
      (ok false)
    )
  )
)

;; Verify plan completion by authority
(define-public (verify-plan-completion (plan-id uint))
  (let
    (
      (plan (unwrap! (map-get? action-plans { plan-id: plan-id }) err-not-found))
      (current-time block-height)
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status plan) status-completed) err-invalid-status)
    
    ;; Mark as verified
    (map-set action-plans
      { plan-id: plan-id }
      (merge plan {
        status: status-verified,
        verified-at: (some current-time),
        verified-by: (some tx-sender)
      })
    )
    
    ;; Clear operator's active plan
    (map-set operator-plans
      { operator-id: (get operator-id plan) }
      {
        active-plan-id: none,
        total-plans: (default-to u0 (get total-plans (map-get? operator-plans { operator-id: (get operator-id plan) })))
      }
    )
    
    (ok true)
  )
)

;; Read-Only Functions

;; Get action plan details
(define-read-only (get-action-plan (plan-id uint))
  (ok (map-get? action-plans { plan-id: plan-id }))
)

;; Get milestone details
(define-read-only (get-milestone (plan-id uint) (milestone-id uint))
  (ok (map-get? plan-milestones { plan-id: plan-id, milestone-id: milestone-id }))
)

;; Get operator's plans
(define-read-only (get-operator-plans (operator-id principal))
  (ok (map-get? operator-plans { operator-id: operator-id }))
)

;; Get compliance record
(define-read-only (get-compliance-record (plan-id uint))
  (ok (map-get? compliance-records { plan-id: plan-id }))
)

;; Get plan status
(define-read-only (get-plan-status (plan-id uint))
  (ok (get status (unwrap! (map-get? action-plans { plan-id: plan-id }) err-not-found)))
)

;; Get plan progress percentage
(define-read-only (get-plan-progress (plan-id uint))
  (let
    (
      (plan (unwrap! (map-get? action-plans { plan-id: plan-id }) err-not-found))
    )
    (if (is-eq (get total-milestones plan) u0)
      (ok u0)
      (ok (/ (* (get completed-milestones plan) u100) (get total-milestones plan)))
    )
  )
)

;; Check if plan is on track
(define-read-only (is-plan-on-track (plan-id uint))
  (let
    (
      (compliance (unwrap! (map-get? compliance-records { plan-id: plan-id }) err-not-found))
    )
    (ok (get on-track compliance))
  )
)

;; Private Functions

;; Update compliance tracking
(define-private (update-compliance (plan-id uint))
  (let
    (
      (plan (unwrap! (map-get? action-plans { plan-id: plan-id }) err-not-found))
      (progress (if (is-eq (get total-milestones plan) u0)
                   u0
                   (/ (* (get completed-milestones plan) u100) (get total-milestones plan))))
      (current-time block-height)
    )
    (map-set compliance-records
      { plan-id: plan-id }
      {
        compliance-percentage: progress,
        last-updated: current-time,
        on-track: (>= progress u50)
      }
    )
    (ok true)
  )
)

