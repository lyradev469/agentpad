# 🎯 AGENTPAD DEPLOYMENT ON TEMPO

## ✅ What We Built

| Component | Status | Location |
|-----------|--------|----------|
| **Contracts** | ✅ Compiled | `agentpad/src/` |
| **Tests** | ✅ 8/8 Pass | `agentpad/test/` |
| **Gas Report** | ✅ Optimal | ~800k deploy |
| **Frontend** | ✅ Ready | `agentpad-frontend/` |
| **Tempo RPC** | ✅ Configured | `https://rpc.moderato.tempo.xyz` |

---

## 🚀 DEPLOY NOW

### Prerequisites
1. **Tempo Wallet** - Create at [wallet.tempo.xyz](https://wallet.tempo.xyz)
2. **Testnet Tokens** - Get from [Tempo Faucet](https://docs.tempo.xyz/quickstart/faucet)
   - pathUSD, alphaUSD for testing
3. **Private Key** - Export from Tempo wallet or use MetaMask

### Step 1: Fund Your Wallet
```bash
# Get testnet tokens from faucet
# Or bridge from another chain to Tempo
```

### Step 2: Update .env with YOUR private key
```bash
cd agentpad

# EDIT .env file:
echo "PRIVATE_KEY=0x_your_real_tempo_private_key" > .env
echo "TEMPO_TESTNET_RPC_URL=https://rpc.moderato.tempo.xyz" >> .env
```

### Step 3: Deploy Contracts
```bash
# Compile first
forge build

# Deploy to Tempo Moderato
~/.foundry/bin/forge script script/DeployAgentPad.s.sol \
  --rpc-url https://rpc.moderato.tempo.xyz \
  --private-key $PRIVATE_KEY \
  --broadcast \
  --verify \
  --slow
```

### Step 4: Get Contract Addresses
Look for output like:
```
AgentRegistry deployed at: 0xABC...123
AgentPad deployed at: 0xDEF...456
```

### Step 5: Update Frontend
Edit these files with your deployed addresses:
- `agentpad-frontend/components/CreateLaunch.tsx` → `AGENT_PAD_ADDRESS`
- `agentpad-frontend/components/LaunchList.tsx` → `AGENT_PAD_ADDRESS`

### Step 6: Launch Frontend
```bash
cd agentpad-frontend
npm run dev
# Open http://localhost:3000
```

---

## 📊 Network Configuration

| Parameter | Value |
|-----------|-------|
| **Name** | Tempo Testnet (Moderato) |
| **Chain ID** | `42431` |
| **RPC URL** | `https://rpc.moderato.tempo.xyz` |
| **Explorer** | `https://explore.tempo.xyz` |
| **Native Token** | USD (TIP-20) |

---

## 🤖 Using Tempo Wallet

Tempo uses **passkey wallets** (not traditional private keys):

### Option A: Connect via Wallet (Recommended)
1. Visit [wallet.tempo.xyz](https://wallet.tempo.xyz)
2. Create/import passkey wallet
3. Fund with testnet tokens
4. Use wallet's built-in dApp connector

### Option B: Export Private Key
1. In Tempo Wallet settings
2. Look for "Export Private Key" or "Recovery Phrase"
3. Use this key in `.env` (⚠️ Keep secret!)

### Option C: Use RPC Provider
For production, integrate Tempo's RPC directly:
```typescript
import { tempoModerato } from '@tempo-xyz/wagmi/chains'
```

---

## 🎯 Quick Test

After deployment, verify contracts exist:

```bash
# Check AgentRegistry
cast call 0x_your_registry_address "admin()" \
  --rpc-url https://rpc.moderato.tempo.xyz

# Check AgentPad
cast call 0x_your_pad_address "launchCount()" \
  --rpc-url https://rpc.moderato.tempo.xyz
```

Expected: Returns your deployer address and `0` respectively.

---

## 📝 Deployment Checklist

- [ ] Tempo wallet created & funded
- [ ] Private key exported (or wallet connected)
- [ ] `.env` updated with correct credentials
- [ ] Contracts deployed via forge script
- [ ] Verify deployment on [Tempo Explorer](https://explore.tempo.xyz)
- [ ] Frontend addresses updated
- [ ] Test creating a launch
- [ ] Test contributing to a launch
- [ ] Deploy frontend to Vercel

---

## 🔧 Troubleshooting

### "Insufficient funds"
- Get more testnet tokens from [Tempo Faucet](https://docs.tempo.xyz/quickstart/faucet)
- Or use a different funded wallet

### "Transaction reverted"
- Ensure you're on Tempo network (chain ID 42431)
- Check TIP-20 token addresses are correct

### "Cannot connect wallet"
- Try MetaMask with custom RPC:
  - Network Name: Tempo Testnet
  - RPC URL: `https://rpc.moderato.tempo.xyz`
  - Chain ID: `42431`
  - Symbol: `USD`
  - Explorer: `https://explore.tempo.xyz`

---

## 🌐 Next Steps After Deploy

1. **Announce** on Tempo community channels
2. **Build agent integrations** (CLI, SDK)
3. **Add analytics** dashboard
4. **Mobile app** integration
5. **Multi-chain** expansion (Base, Arbitrum)

---

**Ready to deploy?** Just need your Tempo wallet credentials! 🚀🌙

Questions? Check:
- [Tempo Docs](https://docs.tempo.xyz)
- [FRONTEND.md](agentpad/FRONTEND.md)
- [DEPLOY.md](agentpad/DEPLOY.md)

Built with ❤️ by Lyrantic 🤖
