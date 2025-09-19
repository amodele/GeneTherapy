# GeneTherapy Smart Contract

A comprehensive synthetic assets smart contract for tracking gene editing and personalized medicine advancements on the Stacks blockchain. This contract enables the creation, trading, and management of tokenized assets representing progress in gene therapy research, clinical trials, and personalized medicine developments.

## Features

### Core Asset Management
- **Asset Creation**: Create synthetic assets representing gene therapy research projects
- **Share Trading**: Purchase and trade shares of gene therapy assets
- **Asset Verification**: Owner-controlled verification system for legitimate projects
- **Research Phase Tracking**: Monitor progress through different research phases

### Research Milestone System
- **Milestone Creation**: Add research milestones to track project progress
- **Achievement Tracking**: Mark milestones as achieved with timestamps
- **Impact Scoring**: Rate milestone importance (0-100 scale)
- **Progress Metrics**: Calculate completion rates and project advancement

### Market Analytics
- **Market Cap Calculation**: Real-time market capitalization tracking
- **Supply Management**: Track total supply vs. circulating supply
- **Holder Analytics**: Monitor asset holder counts and distributions
- **Volume Tracking**: 24-hour trading volume metrics

### Security & Governance
- **Owner Controls**: Contract pause/unpause functionality
- **Access Control**: Creator-only functions for asset management
- **Parameter Validation**: Comprehensive input validation
- **Error Handling**: Detailed error codes and messages

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Token Standard**: Fungible Token (SIP-010 compatible)
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Data Structures

#### Gene Therapy Assets
```clarity
{
  name: (string-ascii 64),
  description: (string-ascii 256),
  research-phase: (string-ascii 32),
  target-condition: (string-ascii 64),
  price-per-share: uint,
  total-supply: uint,
  circulating-supply: uint,
  creator: principal,
  created-at: uint,
  last-updated: uint,
  verified: bool
}
```

#### Research Milestones
```clarity
{
  title: (string-ascii 128),
  description: (string-ascii 256),
  achieved: bool,
  achievement-date: (optional uint),
  impact-score: uint
}
```

#### Asset Metrics
```clarity
{
  market-cap: uint,
  volume-24h: uint,
  holders-count: uint,
  milestone-completion-rate: uint
}
```

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) >= 2.0
- [Node.js](https://nodejs.org/) >= 18.0
- [Stacks CLI](https://docs.stacks.co/stacks-cli)

### Setup
1. Clone the repository:
```bash
git clone <repository-url>
cd GeneTherapy
```

2. Install dependencies:
```bash
cd GeneTherapy_contract
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Creating a Gene Therapy Asset
```clarity
(contract-call? .GeneTherapy create-asset
  "CRISPR-Cas9 Treatment"
  "Gene editing therapy for sickle cell disease using CRISPR-Cas9 technology"
  "Phase II Clinical Trial"
  "Sickle Cell Disease"
  u1000000  ;; 1 STX per share
  u10000000 ;; 10M total supply
)
```

### Purchasing Asset Shares
```clarity
(contract-call? .GeneTherapy purchase-shares
  u1        ;; asset-id
  u100      ;; amount of shares
)
```

### Adding Research Milestones
```clarity
(contract-call? .GeneTherapy add-milestone
  u1  ;; asset-id
  u1  ;; milestone-id
  "FDA IND Approval"
  "Investigational New Drug application approved by FDA"
  u85 ;; impact-score (0-100)
)
```

### Achieving Milestones
```clarity
(contract-call? .GeneTherapy achieve-milestone
  u1  ;; asset-id
  u1  ;; milestone-id
)
```

## Contract Functions Documentation

### Public Functions

#### `create-asset`
Creates a new gene therapy asset with specified parameters.
- **Parameters**: name, description, research-phase, target-condition, price-per-share, total-supply
- **Returns**: Asset ID
- **Access**: Public (any user)

#### `purchase-shares`
Allows users to purchase shares of a gene therapy asset.
- **Parameters**: asset-id, amount
- **Returns**: Number of shares purchased
- **Access**: Public (any user)

#### `verify-asset`
Verifies an asset as legitimate (owner-only function).
- **Parameters**: asset-id
- **Returns**: Boolean success
- **Access**: Contract owner only

#### `add-milestone`
Adds a research milestone to an asset.
- **Parameters**: asset-id, milestone-id, title, description, impact-score
- **Returns**: Boolean success
- **Access**: Asset creator only

#### `achieve-milestone`
Marks a milestone as achieved.
- **Parameters**: asset-id, milestone-id
- **Returns**: Boolean success
- **Access**: Asset creator only

#### `update-research-phase`
Updates the research phase of an asset.
- **Parameters**: asset-id, new-phase
- **Returns**: Boolean success
- **Access**: Asset creator only

#### `toggle-pause`
Pauses or unpauses the contract.
- **Parameters**: None
- **Returns**: Current pause status
- **Access**: Contract owner only

### Read-Only Functions

#### `get-asset`
Retrieves asset details by ID.
- **Parameters**: asset-id
- **Returns**: Asset data or none

#### `get-balance`
Gets the share balance for a holder.
- **Parameters**: asset-id, holder
- **Returns**: Balance amount

#### `get-milestone`
Retrieves milestone details.
- **Parameters**: asset-id, milestone-id
- **Returns**: Milestone data or none

#### `get-asset-metrics`
Gets market metrics for an asset.
- **Parameters**: asset-id
- **Returns**: Metrics data or none

#### `calculate-market-cap`
Calculates the current market capitalization.
- **Parameters**: asset-id
- **Returns**: Market cap value

#### `is-paused`
Checks if the contract is paused.
- **Parameters**: None
- **Returns**: Boolean pause status

#### `get-contract-owner`
Returns the contract owner address.
- **Parameters**: None
- **Returns**: Principal address

## Deployment Guide

### Testnet Deployment
1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments generate --devnet
clarinet deployments apply --devnet
```

### Mainnet Deployment
1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

### Environment Configuration
Update the respective configuration files:
- `settings/Devnet.toml` - Local development
- `settings/Testnet.toml` - Testnet deployment
- `settings/Mainnet.toml` - Production deployment

## Security Notes

### Access Controls
- **Contract Owner**: Can verify assets and pause/unpause contract
- **Asset Creators**: Can manage their own assets and milestones
- **Users**: Can create assets and purchase shares

### Input Validation
- All string inputs have maximum length restrictions
- Numeric inputs are validated for positive values
- Asset existence is verified before operations
- Supply limits are enforced during share purchases

### Error Handling
The contract implements comprehensive error handling with specific error codes:
- `ERR-OWNER-ONLY (u100)`: Owner-only function called by non-owner
- `ERR-NOT-AUTHORIZED (u101)`: Unauthorized access attempt
- `ERR-ASSET-NOT-FOUND (u102)`: Asset doesn't exist
- `ERR-INSUFFICIENT-BALANCE (u103)`: Insufficient balance or supply
- `ERR-INVALID-AMOUNT (u104)`: Invalid amount specified
- `ERR-ASSET-ALREADY-EXISTS (u105)`: Asset already exists
- `ERR-INVALID-PARAMETERS (u106)`: Invalid input parameters

### Best Practices
1. Always verify assets before major investments
2. Monitor milestone achievements for project legitimacy
3. Review research phases for project progression
4. Check market metrics before trading decisions
5. Ensure proper access controls in production deployments

### Audit Recommendations
- Conduct thorough security audits before mainnet deployment
- Test all edge cases and error conditions
- Verify economic models and tokenomics
- Review access control mechanisms
- Test pause/unpause functionality

## Testing

Run the test suite to verify contract functionality:
```bash
# Run all tests
npm test

# Run tests with coverage report
npm run test:report

# Watch mode for development
npm run test:watch
```

## License

This project is licensed under the ISC License.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## Support

For questions and support, please open an issue in the repository or contact the development team.