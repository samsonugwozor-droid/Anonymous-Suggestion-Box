# 📦 Anonymous Suggestion Box

A decentralized anonymous suggestion box smart contract built on the Stacks blockchain using Clarity. This contract enables users to submit suggestions anonymously, vote on them, and allows moderators to manage and review submissions.

## ✨ Features

- 📝 **Anonymous Submissions** - Users can submit suggestions without revealing their identity
- 🗳️ **Voting System** - Upvote or downvote suggestions (one vote per user per suggestion)
- 🏷️ **Categorization** - Organize suggestions by category (General, Feature, Bug, Improvement, Other)
- 📊 **Status Tracking** - Track suggestion lifecycle (Pending, Under Review, Approved, Rejected, Implemented)
- 👥 **Moderator System** - Contract owner can add/remove moderators to manage suggestions
- 📈 **User Statistics** - Track user activity including submissions and votes cast
- 🔒 **Access Control** - Only owner and moderators can update status and close suggestions

## 🎯 Categories

| Code | Category |
|------|----------|
| `u0` | General |
| `u1` | Feature Request |
| `u2` | Bug Report |
| `u3` | Improvement |
| `u4` | Other |

## 📋 Status Codes

| Code | Status |
|------|--------|
| `u0` | Pending |
| `u1` | Under Review |
| `u2` | Approved |
| `u3` | Rejected |
| `u4` | Implemented |

## 🚀 Usage

### Submit a Suggestion

```clarity
(contract-call? .Anonymous-Suggestion-Box submit-suggestion u"Add dark mode to the platform" u1)
```

Returns the suggestion ID if successful.

### Vote on a Suggestion

```clarity
(contract-call? .Anonymous-Suggestion-Box vote-suggestion u1 true)
```

Pass `true` for upvote, `false` for downvote.

### View a Suggestion

```clarity
(contract-call? .Anonymous-Suggestion-Box get-suggestion u1)
```

Returns the full suggestion details including votes and status.

### Check Suggestion Status

```clarity
(contract-call? .Anonymous-Suggestion-Box get-suggestion-status u1)
```

### Get Vote Counts

```clarity
(contract-call? .Anonymous-Suggestion-Box get-suggestion-votes u1)
```

### Check if User Has Voted

```clarity
(contract-call? .Anonymous-Suggestion-Box has-voted u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Update Suggestion Status (Moderator/Owner Only)

```clarity
(contract-call? .Anonymous-Suggestion-Box update-suggestion-status u1 u2)
```

### Close a Suggestion (Moderator/Owner Only)

```clarity
(contract-call? .Anonymous-Suggestion-Box close-suggestion u1)
```

### Add Moderator (Owner Only)

```clarity
(contract-call? .Anonymous-Suggestion-Box add-moderator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Remove Moderator (Owner Only)

```clarity
(contract-call? .Anonymous-Suggestion-Box remove-moderator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Get User Statistics

```clarity
(contract-call? .Anonymous-Suggestion-Box get-user-statistics 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

Returns:
- `suggestions-submitted` - Total suggestions submitted by user
- `votes-cast` - Total votes cast by user
- `last-activity` - Block height of last activity

### Get Total Suggestions

```clarity
(contract-call? .Anonymous-Suggestion-Box get-total-suggestions)
```

### Check if User is Moderator

```clarity
(contract-call? .Anonymous-Suggestion-Box check-moderator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## 🔐 Error Codes

| Code | Error | Description |
|------|-------|-------------|
| `u100` | `err-owner-only` | Action restricted to contract owner |
| `u101` | `err-not-found` | Suggestion not found |
| `u102` | `err-unauthorized` | User lacks required permissions |
| `u103` | `err-already-voted` | User already voted on this suggestion |
| `u104` | `err-invalid-status` | Invalid status code provided |
| `u105` | `err-suggestion-closed` | Suggestion is closed for voting |
| `u106` | `err-invalid-category` | Invalid category code provided |
| `u107` | `err-empty-content` | Suggestion content cannot be empty |

## 🛠️ Development

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed

### Testing

```bash
clarinet check
```

Run unit tests:

```bash
npm install
npm test
```

### Deployment

1. Update your deployment configuration in `Clarinet.toml`
2. Deploy to testnet:

```bash
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

## 📖 Contract Functions

### Public Functions

- `submit-suggestion` - Submit a new suggestion
- `vote-suggestion` - Vote on a suggestion
- `update-suggestion-status` - Update suggestion status (moderator/owner)
- `close-suggestion` - Close a suggestion (moderator/owner)
- `add-moderator` - Add a moderator (owner only)
- `remove-moderator` - Remove a moderator (owner only)

### Read-Only Functions

- `get-suggestion` - Get suggestion details
- `get-suggestion-status` - Get suggestion status
- `get-suggestion-votes` - Get vote counts
- `has-voted` - Check if user voted
- `get-user-vote` - Get user's vote details
- `get-user-statistics` - Get user activity stats
- `get-total-suggestions` - Get total suggestion count
- `get-suggestion-counter` - Get current suggestion counter
- `check-moderator` - Check if user is moderator
- `get-moderator-count` - Get total moderator count
- `get-contract-owner` - Get contract owner address

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

MIT License

## 🔗 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/overview)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/overview)

---

Built with ❤️ on Stacks
