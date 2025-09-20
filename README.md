# PayoutVote

A decentralized shareholder voting system for dividend policies and capital distribution strategies built on the Stacks blockchain using Clarity smart contracts.

## Description

PayoutVote enables shareholders to participate in corporate governance by proposing and voting on dividend policies and capital distribution strategies. The system provides a transparent, immutable voting mechanism where voting power is proportional to share ownership.

## Features

- **Shareholder Management**: Register and manage shareholders with their respective share allocations
- **Proposal Creation**: Shareholders with sufficient shares can create proposals for dividend policies and capital distributions
- **Weighted Voting**: Voting power is proportional to the number of shares owned
- **Time-bound Voting**: Proposals have a defined voting period (approximately 1 week)
- **Majority-based Decisions**: Proposals require majority approval (>50% of total shares) to pass
- **Transparent Results**: All votes and results are permanently recorded on the blockchain
- **Multiple Proposal Types**: Support for both dividend and distribution proposals

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity 2.0
- **Epoch**: 2.5
- **Minimum Proposal Shares**: 1,000 shares
- **Voting Period**: 1,008 blocks (approximately 1 week with 10-minute block times)
- **Majority Threshold**: >50% of total shares

## Installation

### Prerequisites

- [Node.js](https://nodejs.org/) (v14 or higher)
- [Clarinet](https://github.com/hirosystems/clarinet) CLI tool
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/clarinet)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd PayoutVote
```

2. Navigate to the contract directory:
```bash
cd PayoutVote_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Initialize the Contract

The contract owner must initialize the contract with their initial share allocation:

```clarity
(contract-call? .PayoutVote initialize u10000)
```

### Add Shareholders

Only the contract owner can add or update shareholders:

```clarity
(contract-call? .PayoutVote add-shareholder 'SP1234567890 u5000)
```

### Create a Proposal

Shareholders with at least 1,000 shares can create proposals:

```clarity
(contract-call? .PayoutVote create-proposal
  "Q4 Dividend Distribution"
  "Proposal to distribute 5% of company profits as dividends to all shareholders"
  "dividend"
  u1000000
  u5)
```

### Vote on a Proposal

Shareholders vote using their share-weighted voting power:

```clarity
;; Vote in favor
(contract-call? .PayoutVote vote u1 true)

;; Vote against
(contract-call? .PayoutVote vote u1 false)
```

### Finalize a Proposal

After the voting period ends, anyone can finalize the proposal:

```clarity
(contract-call? .PayoutVote finalize-proposal u1)
```

## Contract Functions Documentation

### Public Functions

#### `initialize (initial-shares uint)`
Initializes the contract with the deployer as the first shareholder.
- **Parameters**: `initial-shares` - Number of shares for the contract owner
- **Access**: Contract owner only
- **Returns**: `(ok true)` on success

#### `add-shareholder (shareholder principal) (shares uint)`
Adds or updates a shareholder's share allocation.
- **Parameters**:
  - `shareholder` - Principal address of the shareholder
  - `shares` - Number of shares to allocate
- **Access**: Contract owner only
- **Returns**: `(ok true)` on success

#### `create-proposal (title description proposal-type amount percentage)`
Creates a new proposal for voting.
- **Parameters**:
  - `title` - Proposal title (max 100 characters)
  - `description` - Detailed description (max 500 characters)
  - `proposal-type` - Type of proposal ("dividend" or "distribution")
  - `amount` - Monetary amount involved
  - `percentage` - Percentage of total funds
- **Requirements**: Caller must own at least 1,000 shares
- **Returns**: `(ok proposal-id)` on success

#### `vote (proposal-id uint) (vote-for bool)`
Casts a vote on an active proposal.
- **Parameters**:
  - `proposal-id` - ID of the proposal to vote on
  - `vote-for` - `true` for yes, `false` for no
- **Requirements**: Must be an active shareholder, proposal must be active and within voting period
- **Returns**: `(ok true)` on success

#### `finalize-proposal (proposal-id uint)`
Finalizes a proposal after the voting period ends.
- **Parameters**: `proposal-id` - ID of the proposal to finalize
- **Requirements**: Voting period must have ended
- **Returns**: `(ok "passed")` or `(ok "rejected")`

### Read-Only Functions

#### `get-shareholder (address principal)`
Returns shareholder information for a given address.

#### `get-proposal (proposal-id uint)`
Returns detailed information about a specific proposal.

#### `get-vote (proposal-id uint) (voter principal)`
Returns voting information for a specific voter on a proposal.

#### `get-total-shares ()`
Returns the total number of shares in the system.

#### `get-proposal-counter ()`
Returns the current proposal counter.

#### `is-proposal-active (proposal-id uint)`
Checks if a proposal is currently active and within the voting period.

#### `get-voting-results (proposal-id uint)`
Returns comprehensive voting results including participation rate.

## Deployment Guide

### Development Environment (Devnet)

1. Start a local Stacks node:
```bash
clarinet integrate
```

2. Deploy the contract:
```bash
clarinet deploy --devnet
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`
2. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Security Notes

### Access Controls
- Only the contract owner can initialize the contract and manage shareholders
- Shareholders must be explicitly added by the contract owner
- Minimum share requirements prevent spam proposals

### Voting Integrity
- Each shareholder can only vote once per proposal
- Voting power is proportional to share ownership
- Votes are permanently recorded and cannot be changed
- Proposals have time-bound voting periods

### Error Handling
The contract includes comprehensive error handling:
- `err-owner-only (u100)`: Action restricted to contract owner
- `err-not-shareholder (u101)`: Caller is not a registered shareholder
- `err-proposal-not-found (u102)`: Proposal ID does not exist
- `err-proposal-expired (u103)`: Voting period has ended
- `err-already-voted (u104)`: Shareholder has already voted
- `err-insufficient-shares (u105)`: Insufficient shares to create proposal
- `err-proposal-not-active (u106)`: Proposal is not in active status

### Best Practices
- Verify shareholder authenticity before adding them to the system
- Ensure proposal descriptions are clear and comprehensive
- Monitor voting participation rates for legitimacy
- Consider implementing additional governance mechanisms for critical decisions

## Testing

Run the test suite to verify contract functionality:

```bash
npm test
```

For test coverage and cost analysis:
```bash
npm run test:report
```

For continuous testing during development:
```bash
npm run test:watch
```

## License

This project is licensed under the ISC License.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## Support

For questions, issues, or contributions, please refer to the project's issue tracker or contact the development team.