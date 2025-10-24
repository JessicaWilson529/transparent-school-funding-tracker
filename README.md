# Transparent School Funding Tracker

A blockchain-based system providing complete transparency for school grant funding by tracking every dollar from allocation through spending. This platform enables parents, donors, and community members to see exactly how educational resources are used, ensuring maximum educational impact per dollar spent.

## Overview

The Transparent School Funding Tracker creates an immutable, auditable record of school funding allocation and expenditures. By leveraging blockchain technology, this system builds trust between schools and communities while ensuring accountability and democratic input on funding priorities.

## Core Features

### Budget Allocation Management
- Track budget allocation across educational programs
- Set spending limits and milestone requirements
- Measure program effectiveness and impact
- Monitor student participation rates and outcome improvements
- Enable parent and teacher input on funding decisions
- Support budget amendment procedures
- Generate transparent ROI reports

### Expenditure Documentation
- Create immutable records of all school expenditures
- Verify receipts and confirm vendor payments
- Attribute spending to specific programs
- Manage purchase approval workflows
- Track vendor qualification requirements
- Support competitive bidding processes
- Automate compliance checking
- Generate budget variance alerts
- Provide public reporting dashboards

## Smart Contracts

### 1. Educational Program Allocator
Manages budget allocation across educational programs with comprehensive tracking and measurement capabilities. This contract handles:
- Program budget allocation and spending limits
- Milestone tracking and achievement verification
- Impact measurement criteria
- Student participation and outcome correlation
- Community input collection
- Budget amendments and reallocations
- Program performance reporting

### 2. Expenditure Documentation System
Creates transparent, immutable records of all school expenditures. This contract manages:
- Expenditure record creation and verification
- Receipt documentation and vendor payment confirmation
- Purchase approval workflows
- Vendor qualification tracking
- Competitive bidding processes
- Compliance verification
- Budget variance monitoring
- Public transparency dashboards

## Benefits

**For Schools:**
- Simplified financial reporting
- Automated compliance tracking
- Enhanced community trust
- Data-driven decision making

**For Parents & Donors:**
- Complete funding transparency
- Real-time spending visibility
- Direct input on priorities
- Verified program impact

**For Communities:**
- Democratic participation in funding decisions
- Accountability and oversight
- Evidence-based resource allocation
- Improved educational outcomes

## Technology Stack

- **Blockchain:** Stacks (Bitcoin Layer)
- **Smart Contracts:** Clarity
- **Development Framework:** Clarinet

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/[username]/transparent-school-funding-tracker.git

# Navigate to project directory
cd transparent-school-funding-tracker

# Install dependencies
npm install

# Check contracts
clarinet check

# Run tests
clarinet test
```

## Usage

### Deploy Contracts
```bash
clarinet deploy
```

### Run Tests
```bash
clarinet test
```

### Check Contract Syntax
```bash
clarinet check
```

## Contract Architecture

The system uses two independent smart contracts that work together to provide comprehensive funding transparency:

1. **Educational Program Allocator** - Handles budget planning, allocation, and program performance tracking
2. **Expenditure Documentation System** - Records and verifies all spending transactions with full audit trails

Both contracts maintain their own state and can be queried independently for specific information about funding allocation or expenditure details.

## Security Considerations

- All transactions are recorded on the blockchain for permanent auditability
- Multi-signature requirements for large expenditures
- Role-based access control for different user types
- Automated compliance checks against funding guidelines
- Transparent approval workflows

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

MIT License

## Contact

For questions or support, please open an issue in the GitHub repository.

---

**Building trust through transparency in educational funding.**
