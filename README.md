# DevelopmentChain

DevelopmentChain is a transparent blockchain-based system for managing land use changes and construction permit approvals. Built on the Stacks blockchain using Clarity smart contracts, it provides an immutable and transparent record of land ownership, zoning, and development activities.

## Features

- **Land Parcel Registry**: Register and manage land parcels with detailed information including location, size, current land use, and zoning restrictions
- **Construction Permit Management**: Submit, review, and track construction permit applications with full audit trail
- **Transparent Governance**: Authorized government reviewers can approve or reject permits with recorded justifications
- **Land Use Change Tracking**: Complete history of land use changes tied to approved permits
- **Ownership Transfer**: Secure transfer of land ownership between parties
- **Role-based Access Control**: Separate permissions for land owners, government reviewers, and contract administrators

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity v2
- **Epoch**: 2.5
- **Testing Framework**: Vitest with Clarinet SDK
- **Contract Address**: To be deployed

### Supported Land Use Types

- Residential (0)
- Commercial (1)
- Industrial (2)
- Agricultural (3)
- Mixed Use (4)

### Permit Status Types

- Pending (0)
- Approved (1)
- Rejected (2)
- Revoked (3)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- [Node.js](https://nodejs.org/) v16 or higher
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd DevelopmentChain
```

2. Navigate to the contract directory:
```bash
cd DevelopmentChain_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify installation:
```bash
clarinet check
```

## Usage Examples

### Register a Land Parcel

```clarity
(contract-call? .DevelopmentChain register-land-parcel
  "123 Main Street, City, State"
  u5000  ;; 5000 square feet
  u0     ;; Residential use
  "Single-family residential zoning, max 2 stories")
```

### Submit a Construction Permit

```clarity
(contract-call? .DevelopmentChain submit-permit-application
  u1     ;; parcel-id
  "New Construction"
  "Build a 2-story single-family home with attached garage"
  u0)    ;; proposed land use (residential)
```

### Review a Permit (Authorized Reviewers Only)

```clarity
(contract-call? .DevelopmentChain review-permit
  u1     ;; permit-id
  true   ;; approved
  "Meets all zoning requirements and building codes")
```

### Transfer Land Ownership

```clarity
(contract-call? .DevelopmentChain transfer-land-ownership
  u1     ;; parcel-id
  'SP1234567890ABCDEF)  ;; new owner address
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

- `initialize()` - Initialize contract and set owner as authorized reviewer
- `add-authorized-reviewer(reviewer: principal)` - Add government reviewer (owner only)
- `remove-authorized-reviewer(reviewer: principal)` - Remove reviewer (owner only)

#### Land Management Functions

- `register-land-parcel(location, size, land-use, zoning)` - Register new land parcel
- `transfer-land-ownership(parcel-id, new-owner)` - Transfer ownership of land parcel

#### Permit Management Functions

- `submit-permit-application(parcel-id, permit-type, description, proposed-land-use)` - Submit construction permit
- `review-permit(permit-id, approved, notes)` - Review permit application (reviewers only)

### Read-Only Functions

- `get-land-parcel(parcel-id)` - Retrieve land parcel information
- `get-permit(permit-id)` - Retrieve permit information
- `get-land-use-history(history-id)` - Retrieve land use change history
- `is-authorized-reviewer(reviewer)` - Check if principal is authorized reviewer
- `get-permit-id-nonce()` - Get current permit ID counter
- `get-parcel-id-nonce()` - Get current parcel ID counter
- `get-land-use-name(land-use-type)` - Get human-readable land use type name
- `get-permit-status-name(status)` - Get human-readable permit status name

## Testing

Run the test suite:

```bash
npm test
```

Run tests with coverage and cost analysis:

```bash
npm run test:report
```

Watch mode for continuous testing during development:

```bash
npm run test:watch
```

## Deployment Guide

### Local Development (Devnet)

1. Start local Clarinet environment:
```bash
clarinet integrate
```

2. Deploy the contract:
```bash
clarinet deploy --testnet
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Security Notes

### Access Controls

- **Contract Owner**: Can add/remove authorized reviewers and has administrative privileges
- **Authorized Reviewers**: Government officials who can approve/reject permits
- **Land Owners**: Can register parcels, submit permits, and transfer ownership
- **Public**: Can read all information for transparency

### Security Considerations

1. **Authorization Checks**: All sensitive functions verify caller permissions
2. **Input Validation**: Land use types and permit statuses are validated against defined constants
3. **Ownership Verification**: Land operations require proof of ownership
4. **Immutable Records**: All transactions are permanently recorded on the blockchain
5. **Status Validation**: Permits can only be reviewed when in pending status

### Known Limitations

- Land use history tracking uses permit IDs as unique identifiers
- Contract owner cannot be removed as an authorized reviewer
- No mechanism for permit appeals or status reversals
- Maximum string lengths are enforced for descriptions and locations

## Error Codes

- `u100` - ERR_UNAUTHORIZED: Caller not authorized for this operation
- `u101` - ERR_NOT_FOUND: Requested resource does not exist
- `u102` - ERR_ALREADY_EXISTS: Resource already exists
- `u103` - ERR_INVALID_STATUS: Invalid status for requested operation
- `u104` - ERR_INVALID_PARCEL: Invalid parcel reference

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the ISC License.

## Contract Version

Current Version: 1.0.0

## Support

For technical support or questions about the DevelopmentChain smart contract, please open an issue in the repository.