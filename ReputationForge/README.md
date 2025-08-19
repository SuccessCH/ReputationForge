# ReputationForge 🛡️

A decentralized reputation and credibility system built on the Stacks blockchain, enabling cross-platform reputation tracking and verification.

## Overview

ReputationForge creates a trustless environment where users can build and maintain their reputation across multiple platforms and ecosystems. By leveraging blockchain technology, it provides transparency, immutability, and decentralization to reputation management.

## Key Features

### 🔐 **Decentralized User Profiles**
- Self-sovereign reputation profiles stored on-chain
- Neutral starting reputation score (50/100)
- Immutable registration and activity tracking

### ⭐ **Peer-to-Peer Reputation Reviews**
- Users can rate each other on a 1-10 scale
- Categorized reviews for different interaction types
- Stake-based system to prevent spam and abuse

### 🏆 **Verification System**
- Contract owner and platform managers can verify profiles
- Enhanced credibility for verified users
- Trust indicators for ecosystem participants

### 🌐 **Cross-Platform Integration**
- Connect multiple platforms and ecosystems
- Weighted reputation scoring across platforms
- Unified reputation management

### 💎 **Economic Incentives**
- Minimum stake requirement (1 STX) for submitting reviews
- Collateral system to ensure honest participation
- Economic penalties for malicious behavior

## Contract Functions

### Public Functions

#### User Management
- `register-user()` - Register a new user profile
- `verify-user-profile(user)` - Verify a user profile (admin only)

#### Reputation System
- `submit-reputation-review(user, rating, category)` - Submit a reputation review
- `connect-platform(platform, manager, weight)` - Connect external platform (admin only)

### Read-Only Functions

#### Profile Queries
- `get-user-reputation(user)` - Get complete user reputation data
- `get-reputation-review(reviewer, reviewed-user)` - Get specific review details
- `get-total-users()` - Get total registered users count

#### Status Checks
- `is-user-verified(user)` - Check if user is verified
- `get-reputation-percentage(user)` - Get reputation as percentage (0-100)
- `get-platform-info(platform)` - Get platform connection details

## Reputation Scoring Algorithm

The reputation score is calculated using a weighted average system:

1. **Initial Score**: 5000/10000 (50%)
2. **New Reviews**: Scaled to 1000-10000 range
3. **Final Score**: `(current_score * review_count + new_rating * 1000) / (review_count + 1)`

## Security Features

- **Anti-Self-Review**: Users cannot review themselves
- **Duplicate Prevention**: One review per user pair
- **Stake Requirements**: Economic commitment required for participation
- **Access Controls**: Administrative functions protected
- **Input Validation**: Rating bounds and data integrity checks

## Error Codes

- `u400` - ERR_UNAUTHORIZED: Access denied
- `u401` - ERR_INVALID_RATING: Rating must be 1-10
- `u402` - ERR_SELF_REVIEW: Cannot review yourself
- `u403` - ERR_USER_NOT_FOUND: User profile doesn't exist
- `u404` - ERR_DUPLICATE_REVIEW: Review already submitted
- `u405` - ERR_INSUFFICIENT_STAKE: Insufficient STX balance

## Development

### Prerequisites
- Clarinet CLI
- Stacks wallet

### Deployment
```bash
clarinet deploy --testnet
```

## Use Cases

- **Marketplace Platforms**: Buyer/seller reputation tracking
- **Content Platforms**: Creator and curator credibility
- **Gaming Ecosystems**: Player behavior and skill tracking
- **Professional Networks**: Skill validation and endorsements
- **DeFi Protocols**: Borrower/lender reliability scoring

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Submit a pull request
