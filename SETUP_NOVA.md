# NOVA Miner Setup Script (Subnet 68)

## Prerequisites
- Ubuntu 24.04 LTS
- Python 3.12
- CUDA 12.6 (for GPU)
- RunPod or similar GPU cloud

## Quick Setup

```bash
# 1. Clone the repository
git clone git@github.com:Nekta-01/nova.git
cd nova

# 2. Create .env file (copy from example.env)
cp example.env .env

# 3. Edit .env with your configuration
nano .env
```

## .env Configuration

```bash
# General configs
SUBTENSOR_NETWORK="wss://entrypoint-finney.opentensor.ai:443"
DEVICE_OVERRIDE="cuda"  # or "cpu" for CPU-only

# GitHub authentication (use your token)
GITHUB_TOKEN="ghp_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"

# GitHub configs - FOR MINERS
GITHUB_REPO_NAME="Molecules"
GITHUB_REPO_BRANCH="main"
GITHUB_REPO_OWNER="Nekta-01"
GITHUB_REPO_PATH=""
```

## Install Dependencies

```bash
# For GPU (CUDA 12.6)
./install_deps_cu126.sh

# OR for CPU
./install_deps_cpu.sh

# Activate virtual environment
source .venv/bin/activate
```

## Wallet Setup

```bash
# Restore wallet from seed phrase (if needed)
btcli wallet restore --wallet.name Sentinel --hotkey Ivory

# Or create new wallet
btcli wallet create --wallet.name Sentinel --hotkey default
```

## Run the Miner

```bash
# Activate environment
source .venv/bin/activate

# Run miner
python3 neurons/miner.py \
  --wallet.name Sentinel \
  --wallet.hotkey Ivory \
  --logging.info \
  --network wss://entrypoint-finney.opentensor.ai:443 \
  --subnet 68
```

## Alternative: Run with environment variables

```bash
source .venv/bin/activate

export GITHUB_TOKEN="ghp_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
export GITHUB_REPO_OWNER="Nekta-01"
export GITHUB_REPO_NAME="Molecules"
export GITHUB_REPO_BRANCH="main"

python3 neurons/miner.py \
  --wallet.name Sentinel \
  --wallet.hotkey Ivory \
  --logging.info
```

## Troubleshooting

### NumPy version conflict
```bash
pip install "numpy<2"
```

### RDKit deprecation warnings
```bash
export PYTHONWARNINGS=ignore
```

### Missing modules
```bash
pip install scikit-learn lifelines fair-esm==2.0.0
```

### Substrate interface issues
```bash
pip install substrate-interface==1.6.0
```

## Run in Background (tmux)

```bash
# Create tmux session
tmux new -s nova

# Run miner (within tmux)
source .venv/bin/activate
python3 neurons/miner.py --wallet.name Sentinel --wallet.hotkey Ivory --logging.info

# Detach: Ctrl+B, then D

# Reattach: tmux attach -t nova
```

## Run with nohup (persistent)

```bash
source .venv/bin/activate

nohup python3 neurons/miner.py \
  --wallet.name Sentinel \
  --wallet.hotkey Ivory \
  --logging.info \
  > miner.log 2>&1 &

# Check logs
tail -f miner.log
```
