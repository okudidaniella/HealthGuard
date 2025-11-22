# HealthGuard

A decentralized healthcare resilience pool smart contract for tokenizing pandemic preparedness infrastructure, biodefense capabilities, and medical supply chain robustness on the Stacks blockchain.

## Overview

HealthGuard is a comprehensive Clarity smart contract that enables transparent management of healthcare resources through blockchain technology. The platform facilitates pandemic preparedness by creating a tokenized ecosystem for managing medical assets, biodefense capabilities, and supply chain logistics with verifiable on-chain tracking.

## Features

### Core Functionality

- **Resilience Pool Management**: Participants can join the pool by staking STX tokens and receive health-guard tokens representing their share
- **Healthcare Asset Registry**: Register and track critical medical infrastructure including vaccines, PPE, ventilators, diagnostics, medications, and biodefense equipment
- **Biodefense Capabilities**: Record and activate biodefense capabilities with readiness levels and capacity tracking
- **Supply Chain Tracking**: End-to-end medical supply chain management with verification and location tracking
- **Emergency Response System**: Authorized responders can manage critical operations during emergencies
- **Preparedness Metrics**: Record and track healthcare system readiness over time
- **Token-Based Governance**: Fungible token system (health-guard-token) for pool participation and governance

### Asset Categories

1. Vaccines (Category 1)
2. Personal Protective Equipment / PPE (Category 2)
3. Ventilators (Category 3)
4. Diagnostics (Category 4)
5. Medications (Category 5)
6. Biodefense (Category 6)

### Priority Levels

- Critical (Priority 1)
- High (Priority 2)
- Medium (Priority 3)
- Low (Priority 4)

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Token Standard**: Fungible Token (SIP-010 compatible)
- **Contract Name**: HealthGuard
- **Version**: 1.0.0

### Contract Components

**Token Definitions:**
- `health-guard-token`: Fungible token representing pool shares (1:1 ratio with STX stake)

**Data Variables:**
- `total-pool-value`: Total STX staked in the pool
- `asset-counter`: Counter for healthcare asset IDs
- `supply-chain-counter`: Counter for supply chain entry IDs
- `emergency-mode-active`: Boolean flag for emergency operations
- `minimum-stake-amount`: Minimum STX required to join pool (default: 1 STX)

**Data Maps:**
- `pool-participants`: Tracks participant stakes, tokens, and reputation
- `healthcare-assets`: Registry of medical infrastructure and supplies
- `biodefense-capabilities`: Biodefense readiness and capacity tracking
- `supply-chain-entries`: Supply chain shipment tracking
- `emergency-responders`: Authorized emergency response personnel
- `preparedness-metrics`: Historical preparedness data by block height

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Node.js](https://nodejs.org/) (v14 or higher)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd HealthGuard_contract
```

2. Install dependencies:
```bash
npm install
```

3. Verify the contract:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

### Project Structure

```
HealthGuard_contract/
├── contracts/
│   └── HealthGuard.clar          # Main contract file
├── settings/
│   ├── Devnet.toml               # Devnet configuration
│   ├── Testnet.toml              # Testnet configuration
│   └── Mainnet.toml              # Mainnet configuration
├── tests/                        # Contract tests
├── Clarinet.toml                 # Clarinet project configuration
└── package.json                  # Node.js dependencies
```

## Usage Examples

### Joining the Resilience Pool

Stake STX tokens to join the pool and receive health-guard tokens:

```clarity
(contract-call? .HealthGuard join-pool u1000000)
```

This stakes 1 STX (1,000,000 micro-STX) and mints 1,000,000 health-guard tokens.

### Adding Additional Stake

Increase your stake and receive proportional tokens:

```clarity
(contract-call? .HealthGuard add-stake u500000)
```

### Registering Healthcare Assets

Register medical equipment or supplies:

```clarity
(contract-call? .HealthGuard register-healthcare-asset
  "N95 Respirator Masks"
  u2  ;; CATEGORY-PPE
  u1  ;; PRIORITY-CRITICAL
  u10000  ;; quantity
  u5  ;; value per unit
  "Regional Medical Warehouse - Sector 7")
```

### Creating Supply Chain Entry

Track medical supply shipments:

```clarity
(contract-call? .HealthGuard create-supply-chain-entry
  u1  ;; asset-id
  "Central Distribution Center"
  "Regional Hospital Network"
  u5000  ;; quantity
  u1000)  ;; expected delivery block
```

### Registering Biodefense Capability

Record biodefense infrastructure:

```clarity
(contract-call? .HealthGuard register-biodefense-capability
  "Rapid Response Lab"
  u"High-throughput testing facility for pathogen detection and analysis"
  u4  ;; readiness-level (1-5 scale)
  u1000  ;; capacity
  u50000)  ;; operational-cost
```

### Authorizing Emergency Responders

Only contract owner can authorize responders:

```clarity
(contract-call? .HealthGuard authorize-responder
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  "Medical Supply Coordinator"
  u3)  ;; authorization-level
```

### Querying Pool Information

Get participant details:

```clarity
(contract-call? .HealthGuard get-participant-info 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

Get healthcare asset information:

```clarity
(contract-call? .HealthGuard get-healthcare-asset u1)
```

Check total pool value:

```clarity
(contract-call? .HealthGuard get-total-pool-value)
```

## Contract Functions Documentation

### Public Functions

#### Pool Management

**`join-pool (stake-amount uint)`**
- Joins the resilience pool by staking STX tokens
- Mints health-guard tokens at 1:1 ratio
- Requires minimum stake amount (default 1 STX)
- Returns: `(ok true)` on success

**`add-stake (additional-amount uint)`**
- Adds additional STX stake to existing position
- Mints proportional health-guard tokens
- Only available to existing participants
- Returns: `(ok true)` on success

#### Asset Management

**`register-healthcare-asset`**
- Registers new healthcare infrastructure or supplies
- Parameters: asset-name, category, priority, quantity, value-per-unit, location
- Categories: 1=Vaccines, 2=PPE, 3=Ventilators, 4=Diagnostics, 5=Medications, 6=Biodefense
- Priority: 1=Critical, 2=High, 3=Medium, 4=Low
- Returns: `(ok asset-id)` with new asset ID

**`update-asset-quantity (asset-id uint) (new-quantity uint)`**
- Updates asset inventory quantity
- Requires asset ownership or emergency responder authorization
- Returns: `(ok true)` on success

#### Biodefense Functions

**`register-biodefense-capability`**
- Registers biodefense capability
- Parameters: capability-name, description, readiness-level (1-5), capacity, operational-cost
- Returns: `(ok capability-id)` with new capability ID

**`activate-biodefense (capability-id uint)`**
- Activates biodefense capability for emergency response
- Requires emergency responder authorization
- Returns: `(ok true)` on success

#### Supply Chain Functions

**`create-supply-chain-entry`**
- Creates new supply chain shipment tracking entry
- Parameters: asset-id, origin, destination, quantity, expected-delivery
- Reduces asset quantity at origin
- Returns: `(ok entry-id)` with new entry ID

**`update-supply-chain-location (entry-id uint) (new-location string)`**
- Updates current location of shipment
- Requires emergency responder authorization
- Returns: `(ok true)` on success

**`verify-delivery (entry-id uint)`**
- Verifies and completes delivery
- Updates asset quantity at destination
- Requires emergency responder authorization
- Returns: `(ok true)` on success

#### Authorization Functions

**`authorize-responder (responder principal) (role string) (auth-level uint)`**
- Authorizes emergency responder
- Owner-only function
- Returns: `(ok true)` on success

**`revoke-responder (responder principal)`**
- Revokes emergency responder authorization
- Owner-only function
- Returns: `(ok true)` on success

**`toggle-emergency-mode`**
- Toggles emergency mode on/off
- Owner-only function
- Returns: `(ok bool)` with new status

#### Metrics Functions

**`record-preparedness-metrics`**
- Records preparedness metrics at current block height
- Parameters: total-assets, total-capacity, readiness-score, supply-chain-efficiency
- Requires emergency responder authorization
- Returns: `(ok true)` on success

### Read-Only Functions

**`get-participant-info (participant principal)`**
- Returns participant data including stake-amount, token-balance, join-block, reputation-score

**`get-healthcare-asset (asset-id uint)`**
- Returns complete asset information

**`get-biodefense-capability (capability-id uint)`**
- Returns biodefense capability details

**`get-supply-chain-entry (entry-id uint)`**
- Returns supply chain entry details

**`get-preparedness-metrics (block-height-key uint)`**
- Returns preparedness metrics for specific block height

**`get-total-pool-value`**
- Returns total STX staked in pool

**`get-emergency-mode-status`**
- Returns current emergency mode status

**`get-token-balance (account principal)`**
- Returns health-guard token balance for account

**`get-total-token-supply`**
- Returns total supply of health-guard tokens

**`get-asset-counter`**
- Returns current asset counter value

**`get-supply-chain-counter`**
- Returns current supply chain counter value

**`is-responder-authorized (responder principal)`**
- Checks if address is authorized emergency responder

**`get-contract-owner`**
- Returns contract owner address

## Deployment Guide

### Testnet Deployment

1. Configure your Stacks wallet in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet integrate
```

3. Deploy the contract:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml` with production settings

2. Ensure thorough testing on testnet

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify contract deployment on [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment Setup

1. Authorize initial emergency responders:
```clarity
(contract-call? .HealthGuard authorize-responder <address> <role> <level>)
```

2. Configure minimum stake amount if needed (requires contract upgrade or re-deployment)

3. Register initial healthcare assets

4. Set up monitoring for contract events and pool activity

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to authorize/revoke emergency responders and toggle emergency mode
- **Emergency Responders**: Can update asset quantities, manage supply chain, activate biodefense, and record metrics
- **Asset Owners**: Can create supply chain entries for their assets
- **Pool Participants**: Can stake and receive tokens based on their contributions

### Best Practices

1. **Stake Verification**: Always verify minimum stake requirements before attempting to join pool
2. **Asset Validation**: Ensure category and priority values are within valid ranges (1-6 for categories, 1-4 for priority)
3. **Authorization Checks**: Emergency operations require proper authorization - verify responder status before operations
4. **Supply Chain Integrity**: Verify asset ownership before creating supply chain entries
5. **Quantity Management**: Ensure sufficient asset quantity before initiating shipments

### Security Considerations

- **Immutable Ownership**: Contract owner is set at deployment and cannot be changed
- **Token Minting**: Tokens are only minted when STX is staked (1:1 ratio prevents inflation)
- **No Withdrawal Function**: Current version does not include stake withdrawal - consider this before staking
- **Authorization Model**: Multi-level authorization system prevents unauthorized access to critical functions
- **Data Integrity**: All state changes are atomic and validated through assertions

### Known Limitations

1. No stake withdrawal mechanism implemented - participants should be aware stakes are locked
2. Token transfers are not restricted - tokens can be transferred between addresses
3. Asset deletion is not implemented - assets remain in registry permanently
4. Emergency mode flag exists but has no enforcement mechanisms in current version
5. Reputation score is initialized but not actively calculated or updated

### Audit Recommendations

Before mainnet deployment, consider:
- Third-party security audit of contract logic
- Formal verification of critical functions
- Gas cost analysis for all operations
- Integration testing with supply chain scenarios
- Stress testing pool participation functions
- Review of emergency mode implementation

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-authorized | Caller lacks required authorization |
| u102 | err-invalid-amount | Amount is invalid or below minimum |
| u103 | err-insufficient-balance | Insufficient balance for operation |
| u104 | err-asset-not-found | Asset ID does not exist |
| u105 | err-already-exists | Participant already exists in pool |
| u106 | err-invalid-status | Invalid status or category value |
| u107 | err-invalid-priority | Priority value out of valid range |
| u108 | err-supply-chain-not-found | Supply chain entry not found |

## Contributing

Contributions are welcome. Please ensure:
- All code follows Clarity best practices
- Tests are included for new functionality
- Documentation is updated accordingly
- Security implications are considered

## License

This project is provided as-is for educational and development purposes. Review and modify according to your specific use case and legal requirements.

## Support

For issues, questions, or contributions, please refer to the project repository or contact the development team.

## Version History

- **v1.0.0**: Initial release with core pool, asset registry, biodefense, and supply chain functionality
