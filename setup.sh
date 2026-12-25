#!/usr/bin/env bash
# Install ComfyUI (CPU) + Realistic Vision V6.0 B1 inside the codespace.
# Runs automatically on codespace creation (postCreateCommand); safe to re-run.
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -d ComfyUI/.git ]; then
  git clone --depth 1 https://github.com/Comfy-Org/ComfyUI.git
fi
cd ComfyUI

if [ ! -x .venv/bin/python ]; then
  python3 -m venv .venv
fi
.venv/bin/pip install --upgrade pip wheel
# CPU-only PyTorch (Codespaces has no GPU)
.venv/bin/pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu
.venv/bin/pip install -r requirements.txt

mkdir -p models/checkpoints models/vae output input

CKPT=models/checkpoints/Realistic_Vision_V6.0_NV_B1_fp16.safetensors
if [ ! -s "$CKPT" ]; then
  curl -L --fail -C - -o "$CKPT.part" \
    "https://huggingface.co/SG161222/Realistic_Vision_V6.0_B1_noVAE/resolve/main/Realistic_Vision_V6.0_NV_B1_fp16.safetensors"
  mv "$CKPT.part" "$CKPT"
fi

VAE=models/vae/vae-ft-mse-840000-ema-pruned.safetensors
if [ ! -s "$VAE" ]; then
  curl -L --fail -C - -o "$VAE.part" \
    "https://huggingface.co/stabilityai/sd-vae-ft-mse-original/resolve/main/vae-ft-mse-840000-ema-pruned.safetensors"
  mv "$VAE.part" "$VAE"
fi

# Generate an API token for the proxy if none exists yet
cd ..
if [ ! -s .comfy-token ]; then
  python3 -c "import secrets; print(secrets.token_urlsafe(24))" > .comfy-token
  chmod 600 .comfy-token
fi

ls -lh "ComfyUI/$CKPT" "ComfyUI/$VAE"
ComfyUI/.venv/bin/python -c "import torch; print('torch', torch.__version__, 'cuda', torch.cuda.is_available())"
echo "SETUP_OK - now run: bash start.sh"
