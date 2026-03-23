#!/bin/bash
# restore_runpod.sh - Restore everything after pod failure
# Usage: bash restore_runpod.sh

set -e

echo "🔄 Restoring RunPod backup..."

# 1. Install prerequisites
echo "📦 Installing prerequisites..."
apt-get update && apt-get install -y git python3 python3-pip curl

# 2. Clone repos
echo "📂 Cloning repositories..."
cd /workspace

# Nova miner
git clone https://github.com/metanova-labs/nova.git
cd nova
pip install -r requirements.txt 2>/dev/null || pip install bittensor==9.9.0 bittensor-drand==1.3.0 scalecodec==1.2.12 bt-decode==0.8.0 bittensor-cli==9.19.0
cd ..

# ScienceClaw
git clone https://github.com/Nekta-01/ScienceClaw.git
cd ScienceClaw
npm install -g pnpm
pnpm install
cd ..

# 3. Download and extract backups
echo "⬇️ Downloading backups..."
curl -sL https://github.com/Nekta-01/RunPod-Backups/releases/download/v1.0/backup_nova.tar.gz -o backup_nova.tar.gz
curl -sL https://github.com/Nekta-01/RunPod-Backups/releases/download/v1.0/backup_scienceclaw.tar.gz -o backup_scienceclaw.tar.gz

echo "📂 Extracting backups..."
tar -xzf backup_nova.tar.gz
tar -xzf backup_scienceclaw.tar.gz

# 4. Start services
echo "🚀 Starting services..."

# Fix permissions for ScienceClaw
find /workspace/ScienceClaw/node_modules -type d -exec chmod 755 {} \;

# Start Nova miner (adjust wallet name/hotkey as needed)
cd /workspace/nova
tmux new -d -s miner 'python -m neurons.miner --netuid 68 --wallet.name Sentinel --wallet.hotkey Ivory --subtensor.network finney --logging.debug 2>&1 | tee /workspace/nova/miner.log'

# Start ScienceClaw
cd /workspace/ScienceClaw
tmux new -d -s scienceclaw './scienceclaw run'

echo "✅ Restore complete!"
echo "Run 'tmux attach -t miner' to see nova miner"
echo "Run 'tmux attach -t scienceclaw' to see ScienceClaw"