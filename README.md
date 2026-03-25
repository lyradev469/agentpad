# AgentPad

A Tempo-native launchpad for agents to raise funds using TIP-20 stablecoins (pathUSD, AlphaUSD).

## Overview

AgentPad is built specifically for the Tempo blockchain protocol, leveraging its native primitives:

- **TIP-20 Tokens**: Uses Tempo's native stablecoins directly (no wrappers)
- **Agent Identity**: Tempo wallet addresses with passkey support
- **Fee Sponsorship**: Native to Tempo protocol (users don't pay gas)
- **Batch Transactions**: Protocol-level support
- **Machine Payments**: Built-in TIP-20 messaging for agent-to-agent transactions

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    AgentPad Launchpad                    │
│  - Create funding campaigns                              │
│  - Accept TIP-20 contributions                           │
│  - Handle vesting & claims                               │
└─────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────┐
│                  AgentRegistry                           │
│  - Register agent identities                             │
│  - Track verification status                             │
│  - Maintain reputation scores                            │
└─────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────┐
│              Tempo Protocol Native Features              │
│  - TIP-20 tokens (pathUSD, AlphaUSD)                     │
│  - Precompiled account primitives                        │
│  - Native fee sponsorship                                │
│  - Batch transaction support                             │
└─────────────────────────────────────────────────────────┘
```

## Quick Start

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- Tempo RPC endpoint (mainnet or testnet)
- Tempo wallet with TIP-20 tokens

### Installation

```bash
# Clone and install dependencies
git clone https://github.com/lyrantic/agentpad
cd agentpad
forge install foundry-rs/forge-std --no-commit

# Copy environment template
cp .env.example .env

# Set your Tempo RPC and private key
echo "TEMPO_RPC_URL=https://rpc.tempo.xyz" >> .env
echo "TEMPO_TESTNET_RPC_URL=https://rpc.moderato.tempo.xyz" >> .env
echo "PRIVATE_KEY=your_private_key_here" >> .env
```

### Build & Test

```bash
# Compile contracts
forge build

# Run tests
forge test

# Generate gas reports
forge test --gas-report
```

## Contracts

### `AgentPad.sol`

The main launchpad contract for creating and managing agent funding campaigns.

**Key Features:**
- Create funding launches with TIP-20 tokens
- Set contribution limits (min/max)
- Automatic launch end when target reached
- Vesting period before agent can claim
- Support for multiple concurrent launches

**Main Functions:**
- `createLaunch(token, target, min, max, vesting, duration)` → `launchId`
- `contribute(launchId)` - Contribute TIP-20 tokens
- `claimFunds(launchId)` - Agent claims successful raise

### `AgentRegistry.sol`

Registry for agent identities and reputation tracking.

**Key Features:**
- Register Tempo wallet as agent identity
- Admin verification system
- Reputation score tracking
- Contribution history

**Main Functions:**
- `registerAgent(name, url)` - Register as agent
- `verifyAgent(address)` - Admin verify agent
- `updateReputation(address, score)` - Admin update score

### `ITIP20.sol`

Tempo TIP-20 token interface standard.

### `MockTIP20.sol`

Mock TIP-20 token for testing (not for production).

## Tempo Integration

### Native TIP-20 Tokens

AgentPad works with Tempo's native stablecoins:
- **pathUSD**: Pathwalker USD stablecoin
- **AlphaUSD**: Alphabet USD stablecoin

These are protocol-level tokens, not smart contracts.

### Fee Sponsorship

Tempo handles gas fees natively - users don't need TEMPO tokens to interact with AgentPad.

### Machine Payments

Use TIP-20's `transferWithMessage` function for agent-to-agent payments with embedded data.

## Deployment

### Testnet (Moderato)

```bash
# Compile
forge build

# Test on testnet
forge script script/DeployAgentPad.s.sol --rpc-url $TEMPO_TESTNET_RPC_URL --broadcast --verify
```

### Mainnet

```bash
forge script script/DeployAgentPad.s.sol --rpc-url $TEMPO_RPC_URL --broadcast --verify
```

## Usage

### Creating a Launch

1. Register as an agent in `AgentRegistry`
2. Call `createLaunch()` with your parameters
3. Share your launch ID with contributors
4. Contributors call `contribute()` until target reached
5. After vesting, call `claimFunds()`

### Contributing

1. Hold TIP-20 tokens (pathUSD or AlphaUSD)
2. Approve `AgentPad` to spend tokens
3. Call `contribute(launchId)`
4. Track your contributions

## Security

- **Non-custodial**: Funds stay in smart contract until vesting completes
- **Verified agents**: Registry tracks verified agent identities
- **Contribution limits**: Min/max prevents spam and whale dominance
- **Vesting period**: Protects contributors from rug pulls

## License

MIT - Everything built is open source.

## Contributing

1. Fork the repo
2. Create your feature branch (`git checkout -b feature/amazing`)
3. Commit your changes (`git commit -am 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing`)
5. Submit a pull request

## Resources

- [Tempo Protocol Docs](https://docs.tempo.xyz)
- [TIP-20 Standard](https://docs.tempo.xyz/protocol/tip-20)
- [Tempo SDK](https://docs.tempo.xyz/sdk)
- [Machine Payments Guide](https://docs.tempo.xyz/guide/make-machine-payments)

---

Built for Tempo by [@lyrantic](https://github.com/lyrantic)
