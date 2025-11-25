# RenewTech

A decentralized patent registry for clean energy and sustainable innovation technologies on the Stacks blockchain, enabling inventors to register, verify, and license their intellectual property securely on-chain.

## Overview

RenewTech is a smart contract protocol that provides a transparent and immutable system for managing intellectual property rights in the clean energy and sustainability sectors. The protocol enables inventors to register patents, transfer ownership, and manage licensing agreements while maintaining cryptographic verification of patent authenticity.

## Features

- **Decentralized Patent Registration**: Register clean energy and sustainable innovation patents on-chain with cryptographic hash verification
- **Ownership Management**: Transfer patent ownership with configurable share-based distribution
- **Automated Licensing**: Request and grant licenses with built-in royalty payments and platform fees
- **Patent Verification**: Verify patent authenticity using cryptographic hashes
- **License Tracking**: Monitor active licenses and validate license status
- **Expiration Management**: Automatic handling of patent and license expiration based on block height
- **Inventor Portfolio**: Track all patents owned by individual inventors
- **Revenue Distribution**: Automatic payment distribution to licensors with platform fee collection

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Contract Name**: RenewTech
- **Platform Fee**: 2% (configurable up to 10%)
- **Maximum Royalty**: 100%
- **Epoch**: Latest

## Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks CLI](https://docs.stacks.co/docs/stacks-cli) - For deployment and interaction

## Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd RenewTech
```

2. Install Clarinet (if not already installed):
```bash
# macOS
brew install clarinet

# Windows/Linux - Download from releases
# https://github.com/hirosystems/clarinet/releases
```

3. Navigate to the contract directory:
```bash
cd RenewTech_contract
```

4. Install dependencies:
```bash
npm install
```

5. Verify the installation:
```bash
clarinet --version
```

## Project Structure

```
RenewTech/
├── RenewTech_contract/
│   ├── contracts/
│   │   └── RenewTech.clar          # Main smart contract
│   ├── settings/
│   │   ├── Devnet.toml              # Devnet configuration
│   │   ├── Testnet.toml             # Testnet configuration
│   │   └── Mainnet.toml             # Mainnet configuration
│   ├── Clarinet.toml                # Clarinet project configuration
│   ├── package.json
│   └── tsconfig.json
└── README.md
```

## Usage Examples

### Testing with Clarinet Console

Start the Clarinet console:
```bash
cd RenewTech_contract
clarinet console
```

#### Register a Patent

```clarity
(contract-call? .RenewTech register-patent
  "Solar Panel Efficiency Optimizer"
  "Advanced algorithm for maximizing solar panel energy conversion through real-time angle adjustment and predictive weather analysis"
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
  "Solar Energy"
  u52560  ;; Duration: ~1 year in blocks (assuming 10 min blocks)
  u10     ;; 10% royalty
)
```

#### Request a License

```clarity
(contract-call? .RenewTech request-license
  u1              ;; Patent ID
  "Commercial"    ;; License type
  u26280          ;; Duration: ~6 months
  u1000000        ;; Payment: 1 STX (in microSTX)
)
```

#### Get Patent Details

```clarity
(contract-call? .RenewTech get-patent u1)
```

#### Check License Validity

```clarity
(contract-call? .RenewTech has-valid-license u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Verify Patent Hash

```clarity
(contract-call? .RenewTech verify-patent-hash
  u1
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)
```

### Running Tests

Execute the test suite:
```bash
clarinet test
```

Check contract syntax:
```bash
clarinet check
```

## Contract Functions Documentation

### Public Functions

#### register-patent
Registers a new patent on the blockchain.

**Parameters:**
- `title` (string-ascii 256): Patent title
- `description` (string-ascii 1024): Detailed patent description
- `patent-hash` (buff 32): Cryptographic hash of the patent document
- `category` (string-ascii 64): Patent category (e.g., "Solar Energy", "Wind Power")
- `duration-blocks` (uint): Patent validity duration in blocks
- `royalty-percentage` (uint): Royalty percentage (0-100)

**Returns:** `(response uint uint)` - Patent ID on success

**Requirements:**
- Royalty percentage must be <= 100
- Duration must be > 0

#### request-license
Requests a license for a registered patent with automatic payment processing.

**Parameters:**
- `patent-id` (uint): ID of the patent to license
- `license-type` (string-ascii 32): Type of license (e.g., "Commercial", "Research")
- `duration-blocks` (uint): License duration in blocks
- `payment` (uint): Payment amount in microSTX

**Returns:** `(response uint uint)` - License ID on success

**Requirements:**
- Patent must be active and not expired
- Payment must be > 0
- Caller must have sufficient STX balance

**Payment Distribution:**
- Licensor receives: `payment - royalty - platform_fee`
- Platform fee (2%): Sent to contract owner

#### transfer-patent-ownership
Transfers patent ownership shares to another principal.

**Parameters:**
- `patent-id` (uint): ID of the patent
- `new-owner` (principal): Address of the new owner
- `shares` (uint): Ownership shares to transfer (0-100)

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be the original inventor
- Shares must be <= 100

#### deactivate-patent
Deactivates a patent, preventing new licenses.

**Parameters:**
- `patent-id` (uint): ID of the patent to deactivate

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be the patent inventor

#### revoke-license
Revokes an active license.

**Parameters:**
- `license-id` (uint): ID of the license to revoke

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be the licensor

#### update-platform-fee
Updates the platform fee percentage (admin only).

**Parameters:**
- `new-fee-percentage` (uint): New fee percentage (0-10)

**Returns:** `(response bool uint)`

**Requirements:**
- Caller must be contract owner
- Fee must be <= 10%

### Read-Only Functions

#### get-patent
Retrieves patent details.

**Parameters:**
- `patent-id` (uint): Patent ID

**Returns:** Optional patent record

#### get-patent-ownership
Gets ownership information for a patent.

**Parameters:**
- `patent-id` (uint): Patent ID
- `owner` (principal): Owner address

**Returns:** Optional ownership record with shares

#### get-license
Retrieves license details.

**Parameters:**
- `license-id` (uint): License ID

**Returns:** Optional license record

#### has-valid-license
Checks if an address has a valid, active license for a patent.

**Parameters:**
- `patent-id` (uint): Patent ID
- `licensee` (principal): Licensee address

**Returns:** `bool` - True if valid license exists

#### get-patent-count
Returns the total number of registered patents.

**Returns:** `uint`

#### get-license-count
Returns the total number of issued licenses.

**Returns:** `uint`

#### get-platform-fee
Returns the current platform fee percentage.

**Returns:** `uint`

#### get-inventor-patent
Retrieves a specific patent ID from an inventor's portfolio.

**Parameters:**
- `inventor` (principal): Inventor address
- `index` (uint): Index in the inventor's patent array

**Returns:** Optional patent ID record

#### get-inventor-patent-count
Returns the number of patents owned by an inventor.

**Parameters:**
- `inventor` (principal): Inventor address

**Returns:** `uint`

#### verify-patent-hash
Verifies if a provided hash matches the registered patent hash.

**Parameters:**
- `patent-id` (uint): Patent ID
- `hash` (buff 32): Hash to verify

**Returns:** `bool` - True if hash matches

## Deployment Guide

### Devnet Deployment

1. Start local devnet:
```bash
clarinet integrate
```

2. Deploy contract:
```bash
clarinet deploy --devnet
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
stx get-contract-info <contract-address>.RenewTech
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Update mainnet configuration in `settings/Mainnet.toml`

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify deployment:
```bash
stx get-contract-info <contract-address>.RenewTech --mainnet
```

## Security Considerations

### Access Control
- **Patent Management**: Only patent inventors can deactivate their patents or transfer ownership
- **License Revocation**: Only licensors can revoke issued licenses
- **Platform Fee**: Only the contract owner can modify platform fees (capped at 10%)

### Input Validation
- Royalty percentages are capped at 100%
- Platform fees are capped at 10%
- Patent duration must be greater than 0
- All payment amounts must be greater than 0

### Time-Based Logic
- Patent and license expiration is based on Stacks block height
- Expired patents cannot issue new licenses
- License validity checks include both active status and expiration

### Payment Security
- Payments are processed atomically using STX transfers
- Failed transfers cause the entire transaction to revert
- Platform fees are automatically deducted and sent to contract owner
- No funds are held in the contract (immediate distribution)

### Data Integrity
- Patent hashes provide cryptographic verification of authenticity
- All state changes are immutable and auditable on-chain
- Ownership records maintain share-based tracking

### Known Limitations
- Patents cannot be reactivated once deactivated
- Ownership transfer currently supports only single transfer operations
- License payments are one-time; recurring payments require off-chain coordination
- No refund mechanism for revoked licenses

## Best Practices

1. **Hash Generation**: Use SHA-256 to generate patent hashes from your patent documents
2. **Duration Planning**: Calculate block durations based on ~10 minute block times on Stacks
3. **Royalty Setting**: Consider market standards when setting royalty percentages
4. **License Types**: Use consistent naming conventions for license types across your platform
5. **Payment Amounts**: Always specify amounts in microSTX (1 STX = 1,000,000 microSTX)

## Error Codes

- `u100`: Owner-only operation
- `u101`: Patent or license not found
- `u102`: Unauthorized action
- `u103`: Resource already exists
- `u104`: Invalid patent parameters
- `u105`: Patent not active or expired
- `u106`: Invalid license parameters
- `u107`: Insufficient payment amount

## Development

### Adding Tests

Create test files in the `tests/` directory (to be added):
```bash
mkdir tests
touch tests/RenewTech_test.ts
```

### Code Analysis

Run static analysis:
```bash
clarinet check --analysis
```

## Contributing

Contributions are welcome! Please ensure:
1. All tests pass before submitting PRs
2. Code follows Clarity best practices
3. Documentation is updated for new features
4. Security considerations are addressed

## License

This project is licensed under the MIT License.

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Roadmap

- Multi-signature patent ownership
- Recurring license payment support
- Patent transfer marketplace
- Dispute resolution mechanism
- Integration with IPFS for patent document storage
- Advanced search and filtering capabilities

## Version

Current Version: 1.0.0
