# QUICKSTART — AgentPad on Tempo

## 1. Setup Environment

```bash
cd agentpad

# Install Foundry dependencies
forge install foundry-rs/forge-std --no-commit

# Copy env file
cp .env.example .env

# Edit .env with your Tempo RPC and private key
# TEMPO_RPC_URL=https://rpc.tempo.xyz
# TEMPO_TESTNET_RPC_URL=https://rpc.moderato.tempo.xyz
# PRIVATE_KEY=your_key_here
```

## 2. Build & Test

```bash
# Compile contracts
forge build

# Run all tests
forge test -vvv

# Gas reporting
forge test --gas-report
```

## 3. Deploy to Testnet (Moderato)

```bash
# Set environment variables
export TEMPO_TESTNET_RPC_URL=https://rpc.moderato.tempo.xyz
export PRIVATE_KEY=your_key_here

# Deploy
forge script script/DeployAgentPad.s.sol \
  --rpc-url $TEMPO_TESTNET_RPC_URL \
  --broadcast \
  --verify
```

## 4. Local Testing

### Run a local anvil node (Tempo-compatible):

```bash
anvil --chain-id 909 # Tempo testnet chain ID or use tempo's localnet
```

### Deploy locally:

```bash
PRIVATE_KEY=0x... forge script script/DeployAgentPad.s.sol \
  --rpc-url http://localhost:8545 \
  --broadcast
```

### Run tests:

```bash
forge test
```

## 5. Use the Contracts

### Register as Agent:

```solidity
AgentRegistry registry = AgentRegistry(registryAddress);
registry.registerAgent("MyAgent", "https://myagent.example.com");
```

### Create a Launch:

```solidity
AgentPad pad = AgentPad(payable(padAddress));
uint256 launchId = pad.createLaunch(
    pathUSD_address,      // TIP-20 token
    10000e18,             // Target: 10K tokens
    10e18,                // Min contribution
    1000e18,              // Max contribution
    30 days,              // Vesting
    7 days                // Duration
);
```

### Contribute:

```solidity
// Approve tokens first
ITIP20 token = ITIP20(pathUSD_address);
token.approve(padAddress, 500e18);

// Contribute
pad.contribute(launchId);
```

### Claim Funds:

```solidity
// Wait for launch to end + vesting period
pad.claimFunds(launchId);
```

## 6. Frontend Integration (Next Steps)

Use Tempo SDK + wagmi:

```bash
npm install @tempolabs/sdk wagmi viem
```

```typescript
import { createConfig, http } from 'wagmi'
import { tempoMainnet } from '@tempolabs/sdk/chains'

const config = createConfig({
  chains: [tempoMainnet],
  transports: {
    [tempoMainnet.id]: http(),
  },
})
```

## Tempo-Specific Notes

- **No gas fees for users** — Tempo's native fee sponsorship covers all transactions
- **TIP-20 tokens are protocol-level** — pathUSD and AlphaUSD exist as native primitives
- **Machine payments** — Use `transferWithMessage()` for agent-to-agent transactions with embedded data
- **Batch transactions** — Tempo supports multiple calls in one transaction

## Troubleshooting

### `forge install` fails:

```bash
# Make sure you have foundry installed
curl -L https://foundry.paradigm.xyz | bash
source ~/.bashrc
foundryup
```

### Tests fail with gas errors:

Tempo has different gas limits. Adjust in `foundry.toml`:

```toml
[fuzz]
runs = 100
max_test_rejects = 65536
```

### RPC connection errors:

Check your Tempo RPC URL is correct and accessible. Test with:

```bash
curl -X POST -H "Content-Type: application/json" \
  --data '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' \
  $TEMPO_RPC_URL
```

## Next Steps

1. ✅ Deploy to Tempo testnet
2. ⬜ Build Next.js frontend
3. ⬜ Add agent dashboard
4. ⬜ Integrate Tempo passkey wallets
5. ⬜ Deploy to Tempo mainnet

---

Questions? Check [README.md](./README.md) or [Tempo docs](https://docs.tempo.xyz)
