## Overview

This PR introduces two core smart contracts for the Agro Supply Chain Traceability platform, enabling end-to-end tracking of agricultural products from farm to consumer on the Stacks blockchain.

## Changes

### New Contracts

#### 1. `produce-registry.clar` (270 lines)
A comprehensive contract for registering and tracking crop batches throughout their lifecycle.

**Key Features:**
- Batch registration with complete origin information
- Multi-stage status tracking (registered → growing → harvested → processed → ready-for-transport)
- Farming process documentation with timestamped records
- Harvest information recording with quantity updates
- Farmer-specific batch indexing for easy querying
- Authorization controls ensuring only batch owners can update records

**Public Functions:**
- `register-batch` - Create new crop batch with metadata
- `update-batch-status` - Change batch status through supply chain stages
- `record-harvest` - Record harvest completion with final quantities
- `add-process` - Document farming processes and practices

**Read-Only Functions:**
- `get-batch` - Retrieve complete batch information
- `get-process` - Query specific farming process records
- `get-total-batches` - Get total number of registered batches
- `get-farmer-batch` - Access farmer's batches by index
- `get-farmer-batch-count` - Count batches per farmer
- `get-batch-process-count` - Count processes per batch
- `check-batch-owner` - Verify batch ownership

#### 2. `supply-chain-validator.clar` (339 lines)
A robust contract for validating movements and tracking custody transfers across supply chain stages.

**Key Features:**
- Entity registration system for supply chain participants (farmers, processors, distributors, retailers)
- Sequential stage validation ensuring proper workflow (farm → processing → distributor → retailer → consumer)
- Custody tracking with complete movement history
- Verification system for movement confirmation by receiving parties
- Location and timestamp recording for each transition
- Authorization checks preventing unauthorized transfers

**Public Functions:**
- `register-entity` - Register supply chain participants with credentials
- `initialize-batch-custody` - Start custody tracking for a batch
- `record-movement` - Transfer custody to next supply chain stage
- `verify-movement` - Confirm receipt of goods by receiving entity
- `deactivate-entity` - Disable inactive supply chain participants

**Read-Only Functions:**
- `get-entity` - Retrieve entity registration details
- `get-movement` - Query specific movement records
- `get-batch-custody` - Check current batch holder and stage
- `get-batch-movement` - Access movement history by index
- `get-batch-movement-count` - Count total movements per batch
- `get-total-movements` - Get global movement count
- `check-entity-registered` - Verify entity registration status
- `check-current-holder` - Validate current batch custody

## Technical Details

### Data Structures
- **Batch Management:** Comprehensive maps tracking crop information, farming processes, and ownership
- **Custody Chain:** Immutable movement records with verification status
- **Entity Registry:** Validated participant list with certifications and active status
- **Indexing:** Efficient lookup systems for farmer batches and movement history

### Security
- Owner-only operations with authorization checks
- Validated state transitions preventing invalid status changes
- Entity registration requirements for supply chain participation
- Sequential stage enforcement maintaining workflow integrity

### Standards Compliance
- Clean Clarity syntax following best practices
- No cross-contract calls maintaining independence
- Comprehensive error handling with descriptive codes
- Gas-efficient data structures and operations

## Testing

All contracts pass `clarinet check` validation with only standard warnings for unchecked input parameters (intentional for flexibility).

## Benefits

1. **Transparency:** Immutable blockchain records of product journey
2. **Trust:** Cryptographic verification of authenticity and origin
3. **Efficiency:** Streamlined custody transfers with automated validation
4. **Compliance:** Complete audit trail for regulatory requirements
5. **Food Safety:** Rapid identification of contamination sources for recalls

## Next Steps

- Unit tests implementation in TypeScript
- Integration testing across both contracts
- Deployment to testnet for community testing
- Frontend integration for user interactions
