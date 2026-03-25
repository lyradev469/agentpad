#!/bin/bash
# deploy-tempo.sh - Automated deployment to Tempo Moderato

set -e

echo "🚀 Deploying AgentPad to Tempo Moderato..."

# Check for required env vars
if [ -z "$TEMPO_TESTNET_RPC_URL" ]; then
    echo "❌ Error: TEMPO_TESTNET_RPC_URL not set"
    echo "   Please add to .env file"
    exit 1
fi

if [ -z "$PRIVATE_KEY" ]; then
    echo "❌ Error: PRIVATE_KEY not set"
    echo "   Please add to .env file"
    exit 1
fi

# Source environment
source .env

echo "📡 Using RPC: $TEMPO_TESTNET_RPC_URL"
echo "🔑 Wallet: $(cast wallet address --private-key $PRIVATE_KEY 2>/dev/null || echo "[hidden]")"

# Compile first
echo "🔨 Compiling contracts..."
forge build

# Deploy
echo "📦 Deploying AgentRegistry & AgentPad..."
forge script script/DeployAgentPad.s.sol \
    --rpc-url $TEMPO_TESTNET_RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast \
    --verify \
    --slow

echo "✅ Deployment complete!"
echo ""
echo "📍 Next steps:"
echo "   1. Copy contract addresses from deployment log"
echo "   2. Update .env with AGENT_REGISTRY_ADDRESS and AGENT_PAD_ADDRESS"
echo "   3. Build frontend using FRONTEND.md guide"
echo "   4. Verify contracts on Tempo explorer"
echo ""
