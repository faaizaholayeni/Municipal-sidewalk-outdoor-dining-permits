# Municipal Sidewalk Outdoor Dining Permits

A blockchain-based restaurant licensing platform managing outdoor seating applications, coordinating compliance inspections, and ensuring accessibility standards are maintained.

## Overview

This smart contract system manages municipal outdoor dining permit applications for restaurants seeking to utilize sidewalk space for customer seating. It streamlines the application process, coordinates inspections, verifies accessibility compliance, and issues permits while ensuring proper sidewalk clearance standards are maintained.

## Features

### Core Functionality

- **Permit Application Management**: Submit and track outdoor dining permit requests
- **Accessibility Verification**: Ensure ADA compliance and sidewalk clearance requirements
- **Inspection Coordination**: Schedule and manage compliance inspections
- **Permit Issuance**: Generate and track approved permits with expiration dates
- **Renewal Processing**: Handle permit renewals and modifications
- **Violation Tracking**: Document and manage compliance violations
- **Fee Management**: Track application and permit fees

### Compliance Requirements

1. **Sidewalk Clearance**: Minimum clear path width for pedestrian access
2. **ADA Accessibility**: Full compliance with Americans with Disabilities Act
3. **Safety Standards**: Fire codes and emergency access requirements
4. **Insurance Coverage**: Liability insurance verification
5. **Structural Safety**: Seating structure and barrier compliance

## Smart Contract: `outdoor-dining-permit-manager`

### Data Structures

- **Permit Applications**: Restaurant details, seating plans, dimensions
- **Inspection Records**: Compliance checks, inspector notes, pass/fail status
- **Active Permits**: Issued permits with conditions and expiration dates
- **Violation Records**: Non-compliance documentation and corrective actions
- **Fee Payments**: Application fees, annual fees, penalty payments

### Key Functions

#### Application Management
- `submit-permit-application` - Submit new outdoor dining permit application
- `update-application` - Modify pending application details
- `withdraw-application` - Cancel application request

#### Inspection Process
- `schedule-inspection` - Assign inspector and set inspection date
- `record-inspection-results` - Document inspection findings
- `request-reinspection` - Schedule follow-up inspection

#### Permit Operations
- `issue-permit` - Approve and generate permit
- `renew-permit` - Process permit renewal
- `modify-permit` - Update permit conditions
- `revoke-permit` - Suspend or revoke permit for violations

#### Compliance Tracking
- `record-violation` - Document compliance violation
- `submit-corrective-action` - Record violation remediation
- `verify-compliance` - Confirm corrective actions completed

### Access Control

- **Municipal Administrator**: System configuration and inspector management
- **Permit Inspector**: Conduct inspections and record results
- **Restaurant Owner**: Submit applications and view permit status
- **Public Access**: View active permits and compliance status

## Use Cases

### New Permit Application

1. Restaurant submits application with seating plan and dimensions
2. System validates minimum clearance requirements
3. Application assigned to inspector
4. Inspector conducts site visit and accessibility assessment
5. If compliant, permit is issued with conditions
6. Restaurant receives permit with expiration date
7. Annual renewal reminder generated before expiration

### Inspection Process

1. Inspector receives assignment notification
2. Inspector visits site with checklist
3. Measurements taken for sidewalk clearance
4. Accessibility features verified (ramp access, path width)
5. Safety elements checked (barriers, anchoring)
6. Results recorded in system
7. Pass/fail decision with detailed notes
8. Restaurant notified of outcome

### Violation Management

1. Violation identified during routine check
2. Violation documented with photos and description
3. Restaurant notified with corrective action requirements
4. Deadline set for compliance
5. Follow-up inspection scheduled
6. Corrective actions verified
7. Violation closed or escalated

## Benefits

- **Streamlined Processing**: Digital application and approval workflow
- **Transparency**: Real-time application status tracking
- **Accessibility Assurance**: Consistent ADA compliance verification
- **Public Safety**: Maintained pedestrian access and safety standards
- **Automated Renewals**: Timely renewal reminders and processing
- **Compliance History**: Complete audit trail for all permits
- **Data-Driven Planning**: Analytics on sidewalk usage and compliance patterns

## Technical Requirements

- Stacks blockchain
- Clarity smart contracts
- Clarinet development environment

## Getting Started

### Prerequisites

```bash
# Install Clarinet
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.0.0/clarinet-1.0.0-x86_64-unknown-linux-gnu.tar.gz | tar xz
```

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/Municipal-sidewalk-outdoor-dining-permits.git

# Navigate to project directory
cd Municipal-sidewalk-outdoor-dining-permits

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Testing

The project includes comprehensive unit tests covering:

- Application submission and validation
- Inspection scheduling and recording
- Permit issuance and renewals
- Accessibility compliance verification
- Violation tracking and resolution
- Fee payment processing
- Access control enforcement

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/outdoor-dining-permit-manager_test.ts
```

## Security Considerations

- Only authorized inspectors can record inspection results
- Permit modifications logged with timestamps
- Application data immutable after submission
- Fee payments tracked and verifiable
- Public transparency for active permits
- Privacy protection for applicant contact information

## Future Enhancements

- Integration with municipal GIS mapping systems
- Automated sidewalk clearance calculation from blueprints
- Mobile inspection app for field data entry
- Online payment processing integration
- Public-facing map of permitted outdoor dining locations
- Weather-based permit suspension notifications
- Community feedback integration
- Multi-language application support

## License

MIT License

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.

## Contact

For questions or support, please open an issue in the GitHub repository.

## Acknowledgments

Built with Clarity and Clarinet for the Stacks blockchain ecosystem.
