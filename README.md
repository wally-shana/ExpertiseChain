# ExpertiseChain

ExpertiseChain is a peer-driven system for professional endorsements and capability verification built on the Stacks blockchain. It enables professionals to register, declare skills, and receive endorsements from peers, creating a transparent and verifiable network of expertise.

## Features

- **User Registration**: Professionals can register with a name and bio to create their profile
- **Skill Declaration**: Users can declare skills with self-assessed proficiency levels (1-5 scale)
- **Peer Endorsements**: Registered users can endorse each other's skills with ratings and comments
- **Skill Categories**: Flexible skill categorization system with user-created skill definitions
- **Reputation Tracking**: Track endorsement counts and reputation metrics for skills
- **Transparent Verification**: All endorsements are immutably recorded on the blockchain
- **Anti-Gaming Measures**: Users cannot endorse themselves, and duplicate endorsements are prevented

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

## Project Structure

```
ExpertiseChain/
├── README.md
└── ExpertiseChain_contract/
    ├── contracts/
    │   └── ExpertiseChain.clar
    ├── settings/
    │   ├── Devnet.toml
    │   ├── Testnet.toml
    │   └── Mainnet.toml
    ├── Clarinet.toml
    ├── package.json
    └── tsconfig.json
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks development environment
- Node.js (for running tests)
- npm or yarn

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ExpertiseChain
```

2. Navigate to the contract directory:
```bash
cd ExpertiseChain_contract
```

3. Install test dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Basic User Flow

1. **Register as a user**:
```clarity
(contract-call? .ExpertiseChain register-user "John Doe" "Full-stack developer with 5 years experience")
```

2. **Create a skill category**:
```clarity
(contract-call? .ExpertiseChain create-skill "JavaScript" "Programming")
```

3. **Declare a skill**:
```clarity
(contract-call? .ExpertiseChain declare-skill u1 "JavaScript" u4)
```

4. **Endorse another user's skill**:
```clarity
(contract-call? .ExpertiseChain endorse-skill 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 u1 u5 "Excellent JavaScript skills!")
```

### Query Functions

Get user profile:
```clarity
(contract-call? .ExpertiseChain get-user 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

Get skill reputation:
```clarity
(contract-call? .ExpertiseChain get-skill-reputation 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 u1)
```

Get platform statistics:
```clarity
(contract-call? .ExpertiseChain get-platform-stats)
```

## Contract Functions Documentation

### Public Functions

#### `register-user`
Registers a new user on the platform.
- **Parameters**:
  - `name` (string-ascii 50): User's display name
  - `bio` (string-ascii 200): User's biography/description
- **Returns**: `(ok true)` on success
- **Errors**: `ERR-USER-ALREADY-EXISTS` if user is already registered

#### `update-profile`
Updates an existing user's profile information.
- **Parameters**:
  - `name` (string-ascii 50): Updated display name
  - `bio` (string-ascii 200): Updated biography
- **Returns**: `(ok true)` on success
- **Errors**: `ERR-USER-NOT-FOUND` if user is not registered

#### `create-skill`
Creates a new skill category that users can declare and be endorsed for.
- **Parameters**:
  - `name` (string-ascii 50): Skill name
  - `category` (string-ascii 30): Skill category
- **Returns**: `(ok skill-id)` with the new skill ID
- **No specific errors**

#### `declare-skill`
Allows a user to declare proficiency in a skill.
- **Parameters**:
  - `skill-id` (uint): ID of the skill to declare
  - `skill-name` (string-ascii 50): Name of the skill
  - `proficiency-level` (uint): Self-assessed level (1-5)
- **Returns**: `(ok true)` on success
- **Errors**: `ERR-USER-NOT-FOUND`, `ERR-INVALID-SKILL-LEVEL`

#### `endorse-skill`
Allows one user to endorse another user's skill.
- **Parameters**:
  - `endorsed-user` (principal): Address of user being endorsed
  - `skill-id` (uint): ID of the skill being endorsed
  - `rating` (uint): Rating given (1-5)
  - `comment` (string-ascii 200): Endorsement comment
- **Returns**: `(ok endorsement-id)` with the new endorsement ID
- **Errors**: `ERR-USER-NOT-FOUND`, `ERR-SKILL-NOT-FOUND`, `ERR-ALREADY-ENDORSED`, `ERR-CANNOT-ENDORSE-SELF`, `ERR-INVALID-SKILL-LEVEL`

### Read-Only Functions

#### `get-user`
Retrieves a user's profile information.
- **Parameters**: `user` (principal)
- **Returns**: User profile data or `none`

#### `get-user-skill`
Retrieves information about a user's declared skill.
- **Parameters**: `user` (principal), `skill-id` (uint)
- **Returns**: User skill data or `none`

#### `get-endorsement`
Retrieves a specific endorsement.
- **Parameters**: `endorser` (principal), `endorsed` (principal), `skill-id` (uint)
- **Returns**: Endorsement data or `none`

#### `get-skill`
Retrieves skill definition information.
- **Parameters**: `skill-id` (uint)
- **Returns**: Skill data or `none`

#### `get-platform-stats`
Returns overall platform statistics.
- **Parameters**: None
- **Returns**: Object with total users, endorsements, and next IDs

#### `has-endorsement`
Checks if a specific endorsement exists.
- **Parameters**: `endorser` (principal), `endorsed` (principal), `skill-id` (uint)
- **Returns**: `true` if endorsement exists, `false` otherwise

#### `is-registered`
Checks if a user is registered on the platform.
- **Parameters**: `user` (principal)
- **Returns**: `true` if registered, `false` otherwise

#### `get-skill-reputation`
Gets reputation information for a user's skill.
- **Parameters**: `user` (principal), `skill-id` (uint)
- **Returns**: Skill reputation data or error

## Data Structures

### User Profile
```clarity
{
  name: (string-ascii 50),
  bio: (string-ascii 200),
  registered-at: uint,
  total-endorsements-received: uint,
  total-endorsements-given: uint
}
```

### User Skill
```clarity
{
  skill-name: (string-ascii 50),
  proficiency-level: uint, ;; 1-5 scale
  declared-at: uint,
  endorsement-count: uint
}
```

### Endorsement
```clarity
{
  endorsement-id: uint,
  rating: uint, ;; 1-5 scale
  comment: (string-ascii 200),
  endorsed-at: uint
}
```

### Skill Definition
```clarity
{
  name: (string-ascii 50),
  category: (string-ascii 30),
  created-by: principal,
  created-at: uint
}
```

## Error Codes

- `ERR-NOT-AUTHORIZED` (u100): Unauthorized access
- `ERR-USER-NOT-FOUND` (u101): User does not exist
- `ERR-SKILL-NOT-FOUND` (u102): Skill not found for user
- `ERR-ALREADY-ENDORSED` (u103): User already endorsed this skill
- `ERR-CANNOT-ENDORSE-SELF` (u104): Cannot endorse own skills
- `ERR-USER-ALREADY-EXISTS` (u105): User already registered
- `ERR-INVALID-SKILL-LEVEL` (u106): Skill level must be 1-5

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contract ExpertiseChain
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet integrate --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy using Clarinet:
```bash
clarinet integrate --mainnet
```

## Testing

Run the test suite:
```bash
npm test
```

Run tests with coverage:
```bash
npm run test:report
```

Watch mode for development:
```bash
npm run test:watch
```

## Security Notes

### Implemented Security Measures

1. **Self-Endorsement Prevention**: Users cannot endorse their own skills
2. **Duplicate Endorsement Prevention**: Each user can only endorse another user's skill once
3. **User Validation**: All functions verify user registration before proceeding
4. **Input Validation**: Proficiency levels and ratings are validated to be within 1-5 range
5. **Authorized Access**: Only registered users can perform endorsements

### Security Considerations

1. **Sybil Attacks**: The current implementation doesn't prevent creation of multiple accounts by the same person
2. **Reputation Gaming**: Users could create fake accounts to boost their endorsements
3. **Skill Verification**: Self-declared skills are not verified against external sources
4. **Rate Limiting**: No built-in rate limiting for endorsements or registrations

### Recommendations for Production

1. Implement identity verification mechanisms
2. Add reputation weighting based on endorser credibility
3. Consider implementing stake-based endorsements to increase cost of gaming
4. Add reporting mechanisms for fraudulent activity
5. Implement time-based restrictions on endorsements

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the ISC License.

## Support

For questions, issues, or contributions, please open an issue on the project repository.