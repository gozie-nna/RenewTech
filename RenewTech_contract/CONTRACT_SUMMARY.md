# RenewTech Smart Contract Summary

## Overview
RenewTech is a decentralized protocol for securing clean energy technology and sustainable innovation patents on the Stacks blockchain using Clarity smart contracts.

## Core Features

### 1. Patent Registration
- **Function**: `register-patent`
- Inventors can register their clean energy and sustainable technology patents on-chain
- Each patent includes:
  - Title and description
  - Cryptographic hash for authenticity verification
  - Category classification
  - Duration (in blocks)
  - Royalty percentage for licensing
  - Automatic assignment to inventor

### 2. Patent Licensing System
- **Function**: `request-license`
- Third parties can request licenses for patented technologies
- Features:
  - Automatic payment distribution to patent owner
  - Platform fee collection (default 2%)
  - License duration tracking
  - License type specification
  - STX payment transfers

### 3. Ownership Management
- **Function**: `transfer-patent-ownership`
- Inventors can transfer patent ownership shares to others
- Supports fractional ownership (up to 100 shares)
- Only the original inventor can initiate transfers

### 4. Patent Administration
- **Deactivate Patent**: `deactivate-patent` - Inventors can deactivate their patents
- **Revoke License**: `revoke-license` - Licensors can revoke active licenses
- **Update Platform Fee**: `update-platform-fee` - Contract owner can adjust fees (max 10%)

### 5. Query Functions (Read-Only)
- `get-patent` - Retrieve full patent details
- `get-patent-ownership` - Check ownership shares
- `get-license` - Get license information
- `has-valid-license` - Verify if an address has a valid, active license
- `get-patent-count` - Total number of registered patents
- `get-license-count` - Total number of licenses issued
- `get-platform-fee` - Current platform fee percentage
- `get-inventor-patent` - Get a specific patent by inventor and index
- `get-inventor-patent-count` - Count of patents by inventor
- `verify-patent-hash` - Verify patent authenticity using cryptographic hash

## Data Structures

### Patents Map
Stores comprehensive patent information including inventor, metadata, dates, status, and licensing details.

### Licenses Map
Tracks all issued licenses with licensee, licensor, payment details, and active status.

### Ownership Map
Manages patent ownership shares for fractional ownership support.

## Security Features

1. **Access Control**: Only patent inventors can deactivate patents or transfer ownership
2. **Validation**: Input validation for percentages, durations, and payment amounts
3. **Expiration Tracking**: Automatic validation of patent and license expiration dates
4. **Cryptographic Verification**: Patent hash verification for authenticity
5. **Payment Protection**: Proper STX transfer handling with error checking

## Error Codes
- `u100`: Owner-only operation
- `u101`: Patent/License not found
- `u102`: Unauthorized access
- `u103`: Already exists
- `u104`: Invalid patent data
- `u105`: Patent not active
- `u106`: Invalid license
- `u107`: Insufficient payment

## Use Cases

1. **Clean Energy Inventors**: Register solar, wind, hydro, or other renewable energy patents
2. **Sustainable Tech Companies**: License patented technologies for product development
3. **Research Institutions**: Secure and monetize sustainable innovation research
4. **Patent Verification**: Third parties can verify patent authenticity on-chain
5. **Royalty Distribution**: Automated payment distribution for licensed technologies

## Compilation Status
✅ Contract successfully compiled with Clarity version 3
✅ All syntax checks passed
⚠️ Standard warnings for user input (expected and properly validated)

---
**Contract Version**: 1.0.0
**Blockchain**: Stacks
**Language**: Clarity 3
