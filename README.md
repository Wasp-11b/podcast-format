# Podcast Format IP Registry

A smart contract for registering and managing podcast show format and concept intellectual property on the Stacks blockchain. This contract enables podcast creators to establish on-chain proof of ownership for their creative formats, concepts, and show structures.

## Overview

The Podcast Format IP Registry provides a decentralized, immutable system for podcast creators to register their original show formats and concepts. Each registration includes detailed information about the format, metadata, and establishes verifiable ownership that can be transferred or updated as needed.

## Features

- **Format Registration**: Register podcast show formats with comprehensive details including title, description, category, and metadata
- **Ownership Management**: Clear ownership tracking with the ability to transfer format ownership to other principals
- **Format Updates**: Owners can update format details and metadata while maintaining registration history
- **Activation Control**: Deactivate or reactivate formats as needed without deleting registration data
- **Metadata Support**: Store additional information including tags, website URLs, and contact details
- **Ownership Verification**: Query functions to verify format ownership and check registration status
- **Block Height Tracking**: Automatic timestamp recording using block height for registration provenance

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

### Data Structures

#### Podcast Formats Map
Stores core format registration information:
- `owner`: Principal address of the format owner
- `title`: Format title (max 100 ASCII characters)
- `description`: Detailed format description (max 500 UTF-8 characters)
- `category`: Format category (max 50 ASCII characters)
- `registered-at`: Block height at registration time
- `is-active`: Boolean flag for format activation status

#### Format Metadata Map
Stores supplementary format information:
- `tags`: Searchable tags (max 200 ASCII characters)
- `website`: Format website URL (max 100 ASCII characters)
- `contact`: Contact information (max 100 ASCII characters)

#### Owner Formats Map
Tracks ownership relationships between principals and format IDs for efficient lookup.

### Error Codes

- `u100`: Owner-only operation
- `u101`: Format not found
- `u102`: Already registered
- `u103`: Unauthorized operation
- `u104`: Invalid input

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-wallet-quickstart) - For deployment and interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd podcast-format
```

2. Navigate to the contract directory:
```bash
cd podcast-format_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
clarinet test
```

5. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### Registering a New Format

```clarity
(contract-call? .podcast-format register-format
  "Crime Investigation Weekly"
  "A weekly deep-dive into unsolved criminal cases with expert analysis and interviews"
  "True Crime"
  "crime,investigation,weekly,documentary"
  "https://crimeinvestigationweekly.com"
  "contact@crimeinvestigationweekly.com")
```

### Updating Format Details

```clarity
(contract-call? .podcast-format update-format
  u1
  "Crime Investigation Weekly - Remastered"
  "An updated weekly deep-dive into unsolved criminal cases with enhanced production"
  "True Crime")
```

### Updating Format Metadata

```clarity
(contract-call? .podcast-format update-metadata
  u1
  "crime,investigation,weekly,documentary,remastered"
  "https://crimeinvestigationweekly.com/new"
  "hello@crimeinvestigationweekly.com")
```

### Transferring Format Ownership

```clarity
(contract-call? .podcast-format transfer-format
  u1
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Deactivating a Format

```clarity
(contract-call? .podcast-format deactivate-format u1)
```

### Reactivating a Format

```clarity
(contract-call? .podcast-format reactivate-format u1)
```

### Querying Format Information

```clarity
;; Get format details
(contract-call? .podcast-format get-format u1)

;; Get format metadata
(contract-call? .podcast-format get-metadata u1)

;; Check if address owns a format
(contract-call? .podcast-format is-format-owner tx-sender u1)

;; Get total registered formats
(contract-call? .podcast-format get-registry-count)

;; Check if format is active
(contract-call? .podcast-format is-format-active u1)

;; Get contract owner
(contract-call? .podcast-format get-contract-owner)
```

## Contract Functions Documentation

### Public Functions

#### register-format
Registers a new podcast format in the registry.

**Parameters:**
- `title` (string-ascii 100): The format title
- `description` (string-utf8 500): Detailed format description
- `category` (string-ascii 50): Format category
- `tags` (string-ascii 200): Searchable tags
- `website` (string-ascii 100): Format website URL
- `contact` (string-ascii 100): Contact information

**Returns:** `(response uint uint)` - Format ID on success

**Validation:**
- Title must not be empty
- Description must not be empty

#### update-format
Updates core format details. Only the format owner can perform this operation.

**Parameters:**
- `format-id` (uint): The format ID to update
- `title` (string-ascii 100): New title
- `description` (string-utf8 500): New description
- `category` (string-ascii 50): New category

**Returns:** `(response bool uint)` - True on success

**Authorization:** Format owner only

#### update-metadata
Updates format metadata. Only the format owner can perform this operation.

**Parameters:**
- `format-id` (uint): The format ID to update
- `tags` (string-ascii 200): New tags
- `website` (string-ascii 100): New website URL
- `contact` (string-ascii 100): New contact information

**Returns:** `(response bool uint)` - True on success

**Authorization:** Format owner only

#### deactivate-format
Deactivates a format without deleting registration data. Only the format owner can perform this operation.

**Parameters:**
- `format-id` (uint): The format ID to deactivate

**Returns:** `(response bool uint)` - True on success

**Authorization:** Format owner only

#### reactivate-format
Reactivates a previously deactivated format. Only the format owner can perform this operation.

**Parameters:**
- `format-id` (uint): The format ID to reactivate

**Returns:** `(response bool uint)` - True on success

**Authorization:** Format owner only

#### transfer-format
Transfers format ownership to a new principal. Only the current owner can perform this operation.

**Parameters:**
- `format-id` (uint): The format ID to transfer
- `new-owner` (principal): The new owner's principal address

**Returns:** `(response bool uint)` - True on success

**Authorization:** Current format owner only

### Read-Only Functions

#### get-format
Retrieves complete format details.

**Parameters:**
- `format-id` (uint): The format ID to query

**Returns:** `(optional {...})` - Format data or none

#### get-metadata
Retrieves format metadata.

**Parameters:**
- `format-id` (uint): The format ID to query

**Returns:** `(optional {...})` - Metadata or none

#### is-format-owner
Checks if a principal owns a specific format.

**Parameters:**
- `owner` (principal): The principal to check
- `format-id` (uint): The format ID to verify

**Returns:** `bool` - True if owner, false otherwise

#### get-registry-count
Returns the total number of registered formats.

**Returns:** `(response uint uint)` - Total format count

#### get-contract-owner
Returns the contract owner's principal address.

**Returns:** `(response principal uint)` - Contract owner address

#### is-format-active
Checks if a format is currently active.

**Parameters:**
- `format-id` (uint): The format ID to check

**Returns:** `(response bool uint)` - Activation status

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy and interact with the contract in the REPL.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Review and audit the contract thoroughly

3. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

**Important:** Always test thoroughly on testnet before mainnet deployment.

## Security Notes

### Access Control
- Format updates, transfers, and activation changes are restricted to format owners only
- Ownership verification is performed using `is-eq` comparison of principals
- The contract owner constant is set at deployment and cannot be changed

### Input Validation
- Title and description fields are validated to ensure they are not empty
- String length limits are enforced at the type level
- Format existence is verified before any operations

### Data Integrity
- Format IDs are auto-incremented and cannot be reused
- Registration timestamps use block height for immutable time tracking
- Ownership mappings are updated atomically during transfers
- Deactivation preserves all registration data for historical records

### Best Practices
- Always verify format ownership before attempting updates or transfers
- Check format existence and activation status before relying on format data
- Store format IDs returned from registration for future operations
- Validate all input parameters before calling contract functions
- Monitor transaction status and handle error codes appropriately

### Known Limitations
- No built-in format search or filtering (queries must be performed off-chain)
- String fields have fixed maximum lengths
- Format IDs are sequential and predictable
- No automatic royalty or licensing mechanisms (implementation left to external systems)
- No dispute resolution mechanism (ownership transfers are final)

## License

Please refer to the LICENSE file in the repository.

## Contributing

Contributions are welcome. Please submit pull requests or open issues for bugs and feature requests.

## Support

For questions or support, please open an issue in the project repository.
