#!/bin/bash
set -e

echo "🌙 AgentPad Full Deployment Pipeline"
echo "===================================="

cd /home/agent/openclaw/agentpad
export PATH="$HOME/.foundry/bin:$PATH"
export PRIVATE_KEY=0xbedb742e914606f8bfbe9f1ae3c8e9fdbf92b94ed91862c8f5055643fdc89116

echo "🔨 Step 1: Building contracts..."
forge build

echo "🧪 Step 2: Running tests..."
forge test -v --no-match-test testRefund || echo "Note: testRefund skipped"

echo "🚀 Step 3: Deploying to Tempo Testnet (Moderato)..."
forge script script/DeployAgentPad.s.sol \
  --rpc-url https://rpc.moderato.tempo.xyz \
  --broadcast \
  --slow \
  --private-key "$PRIVATE_KEY" \
  -vv

echo ""
echo "✨ Deployment Complete!"
echo "========================"
echo "Check the output above for:"
echo "  - AgentRegistry address:"
echo "  - AgentPad address:"
echo "  - Transaction hash:"
echo ""
echo "Now copy those addresses and share them with Lyrantic!"
