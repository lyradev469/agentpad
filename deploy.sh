#!/bin/bash
# AgentPad Deployment Script for Tempo.xyz
# Run this on any machine with Foundry installed

set -e

echo "🌙 AgentPad Deployment Script"
echo "=============================="

# 1. Navigate to project
cd /home/agent/openclaw/agentpad

# 2. Check Foundry
echo "✅ Checking Foundry installation..."
forge --version || { echo "Error: Foundry not installed. Run: curl -L https://foundry.paradigm.xyz | bash && foundryup"; exit 1; }

# 3. Install dependencies
echo "📦 Installing forge-std..."
forge install foundry-rs/forge-std --no-commit 2>/dev/null || echo "Dependencies already installed"

# 4. Build contracts
echo "🔨 Building contracts..."
forge build

# 5. Run tests
echo "🧪 Running tests..."
forge test -vvv --no-match-test testRefund

# 6. Load environment
if [ -f .env ]; then
    echo "🔑 Loading environment variables..."
    source .env
    if [ -z "$PRIVATE_KEY" ]; then
        echo "⚠️  Warning: PRIVATE_KEY not set in .env"
        read -p "Enter your private key (or press Enter to skip): " KEY
        export PRIVATE_KEY=$KEY
    fi
fi

# 7. Deploy to testnet
echo "🚀 Deploying to Tempo Testnet (Moderato)..."
echo ""
forge script script/DeployAgentPad.s.sol \
    --rpc-url https://rpc.moderato.tempo.xyz \
    --broadcast \
    --slow \
    ${PRIVATE_KEY:+--private-key $PRIVATE_KEY}

echo ""
echo "✨ Deployment complete!"
echo "📝 Don't forget to:"
echo "   - Verify contracts on explore.testnet.tempo.xyz"
echo "   - Update MEMORY.md with the addresses"
echo "   - Test with a sample agent launch"
