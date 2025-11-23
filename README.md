# Bus Operator Corrective Action Plan Monitoring

A blockchain-based performance management platform for documenting improvement plans, tracking progress, and ensuring compliance in bus operator performance management.

## Overview

This smart contract system provides a transparent and immutable framework for managing corrective action plans for bus operators. It enables transit authorities to document operator performance issues, create improvement plans, track compliance milestones, and maintain comprehensive records of corrective actions.

## Key Features

### Corrective Action Plan Management
- **Plan Creation**: Document detailed improvement plans for underperforming bus operators
- **Progress Tracking**: Monitor milestone completion and compliance status
- **Verification System**: Authority-verified completion with timestamp tracking
- **Performance Support**: Structured approach to operator development and improvement

### Compliance Monitoring
- **Milestone Tracking**: Track individual corrective action steps and requirements
- **Deadline Management**: Monitor compliance timelines and completion dates
- **Status Monitoring**: Real-time tracking of plan progress and operator performance
- **Documentation**: Comprehensive audit trail of all corrective actions

### Operator Performance Support
- **Structured Improvement**: Clear guidelines and expectations for performance enhancement
- **Progress Visibility**: Transparent tracking of improvement efforts
- **Authority Oversight**: Administrative controls for plan management
- **Historical Records**: Complete history of corrective actions and outcomes

## Technical Architecture

### Smart Contract: `corrective-action-monitor`

The core contract manages the entire lifecycle of corrective action plans:

#### Data Structures
- **Action Plans**: Stores plan details, operator info, creation date, and status
- **Milestones**: Tracks individual action items with descriptions and completion status
- **Progress Records**: Documents compliance verification and completion timestamps

#### Core Functions
- `create-action-plan`: Initialize new corrective action plans for operators
- `add-milestone`: Define specific improvement requirements and deadlines
- `complete-milestone`: Mark milestones as completed with verification
- `verify-completion`: Authority verification of plan completion
- `get-plan-status`: Retrieve current status and progress information

#### Access Control
- Authority-only functions for plan creation and verification
- Operator read access to their own plans and milestones
- Public transparency for completed corrective actions

## Use Cases

1. **Performance Documentation**: Document specific performance issues requiring corrective action
2. **Improvement Planning**: Create structured plans with measurable improvement goals
3. **Compliance Tracking**: Monitor operator progress through required corrective actions
4. **Verification**: Authority validation of completed improvement requirements
5. **Audit Trail**: Maintain permanent records for regulatory compliance

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks blockchain development environment
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/vsadiku060/Bus-operator-corrective-action-plan-monitoring.git

# Navigate to project directory
cd Bus-operator-corrective-action-plan-monitoring

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Development

```bash
# Run contract checks
clarinet check

# Run tests
npm test

# Open Clarinet console
clarinet console
```

## Contract Deployment

The contract can be deployed to Stacks blockchain networks:

- **Devnet**: Local development and testing
- **Testnet**: Public testing environment
- **Mainnet**: Production deployment

Configuration files for each network are located in the `settings/` directory.

## Testing

Comprehensive test suite covering:
- Action plan creation and management
- Milestone tracking and completion
- Authority verification processes
- Access control and permissions
- Error handling and edge cases

Run tests with:
```bash
npm test
```

## Security Considerations

- **Authority Control**: Only authorized transit authorities can create and verify plans
- **Data Immutability**: All corrective action records are permanently stored on-chain
- **Privacy**: Operator-specific information protected by access controls
- **Audit Trail**: Complete history of all actions for regulatory compliance

## Contributing

Contributions are welcome! Please ensure:
1. All contracts pass `clarinet check`
2. Tests are included for new features
3. Code follows Clarity best practices
4. Documentation is updated accordingly

## License

MIT License - see LICENSE file for details

## Support

For questions, issues, or feature requests, please open an issue on GitHub.

## Acknowledgments

Built with Clarinet and Stacks blockchain technology to improve transit operator performance management and public transportation safety.
