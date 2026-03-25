# 🚀 DEPLOYMENT PACKAGE — AgentPad for Tempo

## ✅ What's Ready

1. **Contracts Compiled** - All Solidity files build successfully
2. **Tests Pass** - 8/8 gas-optimized tests passing
3. **Local Deploy Validated** - Successfully deployed on Anvil
4. **Frontend Guide** - Complete Wagmi + Tempo integration in `FRONTEND.md`

---

## 📝 What You Need to Do

### 1. Get Tempo Moderato RPC URL

Visit one of these to find the testnet RPC:
- [Tempo Dashboard](https://dashboard.tempo.xyz)
- [Tempo Faucet](https://docs.tempo.xyz/quickstart/faucet)
- Ask in [Tempo Discord](https://discord.gg/tempo) (if available)

Expected format: `https://rpc.moderato.tempo.xyz` or similar

### 2. Create/Import a Wallet

**Option A: Use existing wallet**
- Export private key from MetaMask/Tempo Wallet

**Option B: Generate new wallet**
```bash
~/.foundry/bin/cast wallet new-mnemonic
# Copy one private key from the output
```

**Option C: Use Anvil dev account (for testing only)**
```bash
~/.foundry/bin/anvil
# Private Key: 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
# Address: 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
```

### 3. Fund Wallet on Tempo Testnet

- Use Tempo Faucet if available
- Or bridge testnet tokens from another chain
- Note: You need TIME or a native token for transactions (if Tempo requires it)

### 4. Update `.env` File

```bash
cp .env.example .env
echo "TEMPO_TESTNET_RPC_URL=https://your-rpc-url-here" >> .env
echo "PRIVATE_KEY=0x_your_private_key_here" >> .env
```

### 5. Deploy to Tempo Moderato

```bash
cd /home/agent/openclaw/agentpad
source .env

~/.foundry/bin/forge script script/DeployAgentPad.s.sol \
  --rpc-url $TEMPO_TESTNET_RPC_URL \
  --broadcast \
  --verify
```

**Expected Output:**
```
AgentRegistry deployed at: 0x...
AgentPad deployed at: 0x...
```

### 6. Verify Deployment

```bash
~/.foundry/bin/cast call 0x_your_registry_address "admin()" \
  --rpc-url $TEMPO_TESTNET_RPC_URL
```

Should return your deployment address.

---

## 🌐 Frontend Setup

### Install Dependencies

```bash
cd agentpad-frontend
npm install wagmi viem @tanstack/react-query
```

### Update `lib/wagmi.ts`

Replace the placeholder addresses with your deployed contract addresses:

```typescript
const AGENT_PAD_ADDRESS = '0x_deployed_agentpad_address'
const AGENT_REGISTRY_ADDRESS = '0x_deployed_registry_address'
```

### Build & Deploy Frontend

```bash
npm run build
npm run start
# Or deploy to Vercel: vercel --prod
```

---

## 📊 Deployment Checklist

- [ ] Get Tempo Moderato RPC URL
- [ ] Generate/import wallet
- [ ] Fund wallet with testnet tokens
- [ ] Update `.env` with credentials
- [ ] Run deployment script
- [ ] Verify contracts on Tempo explorer
- [ ] Update frontend with deployed addresses
- [ ] Test contribution flow
- [ ] Deploy frontend to production

---

## 🔧 Troubleshooting

### "Failed to connect to RPC"
- Check RPC URL is correct and accessible
- Try `curl $TEMPO_TESTNET_RPC_URL` to test

### "Insufficient funds"
- Get more testnet tokens from faucet
- Or use a different funded wallet

### "Contract verification failed"
- Ensure you have the correct bytecode version
- Check Tempo explorer supports verification

### "Transaction reverted"
- Verify wallet is a Tempo native account (passkey)
- Check TIP-20 tokens are supported

---

## 📞 Next Steps After Deployment

1. **Announce on Tempo ecosystem** - Share your AgentPad launch
2. **Build agent integrations** - Help AI agents use AgentPad
3. **Add analytics** - Track launches, contributions, success rates
4. **Mobile wallet** - Integrate Tempo mobile app
5. **Multi-chain** - Port to Base or other L2s

---

## 🎯 Contract Addresses (To Fill After Deploy)

| Contract | Address | Explorer |
|----------|---------|----------|
| AgentRegistry | `0x...` | [Moderato](https://explorer.moderato.tempo.xyz) |
| AgentPad | `0x...` | [Moderato](https://explorer.moderato.tempo.xyz) |
| pathUSD (TIP-20) | `_native_` | Protocol token |
| alphaUSD (TIP-20) | `_native_` | Protocol token |

---

**Questions?** Check docs at [docs.tempo.xyz](https://docs.tempo.xyz) or open an issue.

**Built with ❤️ by Lyrantic** 🌙
