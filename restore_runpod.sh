#!/bin/bash
# restore_runpod.sh - Full restore after pod failure
# Run this on a fresh RunPod and everything will be restored automatically

set -e

echo "🔄 Restoring RunPod backup..."

# ============================================================================
# 1. INSTALL PREREQUISITES
# ============================================================================
echo "📦 Installing prerequisites..."
apt-get update && apt-get install -y git python3 python3-pip curl tmux lsof psmisc nodejs npm

# Install Node.js 22 (required for ScienceClaw)
curl -fsSL https://deb.nodesource.com/setup_22.x | bash - 
apt-get install -y nodejs

# ============================================================================
# 2. CLONE REPOSITORIES
# ============================================================================
echo "📂 Cloning repositories..."
cd /workspace

# Nova miner (MetaNova subnet 68)
git clone https://github.com/metanova-labs/nova.git

# ScienceClaw
git clone https://github.com/Nekta-01/ScienceClaw.git

# ============================================================================
# 3. INSTALL NOVA DEPENDENCIES (with all fixes)
# ============================================================================
echo "⚙️ Setting up Nova miner..."
cd /workspace/nova

# Fix bittensor version conflicts
pip install --no-deps bittensor==9.9.0
pip install bittensor-drand==1.3.0
pip install scalecodec==1.2.12
pip install bt-decode==0.8.0 bittensor-cli==9.19.0
pip install async-substrate-interface==1.5.0

# Apply API fix for bittensor 9.x
sed -i 's/bt\.subtensor/bt.Subtensor/g' neurons/miner.py 2>/dev/null || true

# Add decode_metadata stub if needed
if ! grep -q "decode_metadata" neurons/miner.py 2>/dev/null; then
    sed -i 's/from bittensor.core.chain_data.utils import decode_metadata/try:\n    from bittensor.core.chain_data.utils import decode_metadata\nexcept ImportError:\n    def decode_metadata(*args, **kwargs):\n        return {}/' neurons/miner.py 2>/dev/null || true
fi

# ============================================================================
# 4. SETUP WALLET (restore from backup or use existing)
# ============================================================================
echo "🔐 Wallet setup..."
# Note: Restore ~/.bittensor/wallets from backup if you have one
# Otherwise create new: btcli wallet create

# ============================================================================
# 5. INSTALL SCIENCECLAW DEPENDENCIES (with all fixes)
# ============================================================================
echo "🔬 Setting up ScienceClaw..."
cd /workspace/ScienceClaw

# Install pnpm
npm install -g pnpm

# Install dependencies
pnpm install

# Fix plugin permissions (critical!)
find node_modules -type d -exec chmod 755 {} \;

# ============================================================================
# 6. DOWNLOAD AND EXTRACT BACKUPS
# ============================================================================
echo "⬇️ Downloading backups from GitHub..."
cd /workspace
curl -sL https://github.com/Nekta-01/RunPod-Backups/releases/download/v1.0/backup_nova.tar.gz -o backup_nova.tar.gz
curl -sL https://github.com/Nekta-01/RunPod-Backups/releases/download/v1.0/backup_scienceclaw.tar.gz -o backup_scienceclaw.tar.gz

echo "📂 Extracting backups..."
tar -xzf backup_nova.tar.gz
tar -xzf backup_scienceclaw.tar.gz

# ============================================================================
# 7. CONFIGURE ENVIRONMENT
# ============================================================================
echo "⚡ Configuring..."

# ScienceClaw .env
cd /workspace/ScienceClaw
cp .env.example .env 2>/dev/null || true

# Add your API keys (REPLACE THESE WITH YOUR ACTUAL KEYS)
# DeepSeek API Key
echo "DEEPSEEK_API_KEY=sk-YOUR-KEY-HERE" >> .env
echo "DEEPSEEK_BASE_URL=https://api.deepseek.com/v1" >> .env

# Telegram Bot Token
echo "TELEGRAM_BOT_TOKEN=YOUR-BOT-TOKEN" >> .env

# Gateway Auth Token
echo "GATEWAY_AUTH_TOKEN=secure_token_123" >> .env

# ============================================================================
# 8. START SERVICES
# ============================================================================
echo "🚀 Starting services..."

# Kill any existing sessions
tmux kill-session -t miner 2>/dev/null || true
tmux kill-session -t scienceclaw 2>/dev/null || true

# Start Nova miner with debug logging
cd /workspace/nova
tmux new -d -s miner 'python -m neurons.miner --netuid 68 --wallet.name Sentinel --wallet.hotkey Ivory --subtensor.network finney --logging.debug 2>&1 | tee /workspace/nova/miner.log'

# Start ScienceClaw
cd /workspace/ScienceClaw
tmux new -d -s scienceclaw './scienceclaw run'

# ============================================================================
# 9. VERIFY
# ============================================================================
sleep 5

echo ""
echo "✅ RESTORE COMPLETE!"
echo "========================"
echo ""
echo "📊 Check status:"
echo "  Nova miner:     tmux attach -t miner"
echo "  ScienceClaw:    tmux attach -t scienceclaw"
echo ""
echo "📝 Next steps:"
echo "  1. Edit /workspace/ScienceClaw/.env with your actual API keys"
echo "  2. Restart ScienceClaw: cd /workspace/ScienceClaw && ./scienceclaw restart"
echo "  3. Check miner logs: tail -f /workspace/nova/miner.log"
echo ""