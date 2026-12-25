#!/usr/bin/env bash
# Start ComfyUI (8188, private) + token proxy (8189).
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -x ComfyUI/.venv/bin/python ]; then
  echo "Not set up yet - running setup.sh first"
  bash setup.sh
fi

pkill -f "main.py --listen" 2>/dev/null || true
pkill -f "proxy.py" 2>/dev/null || true
pkill -f "tail -f comfy.log" 2>/dev/null || true
sleep 1

(cd ComfyUI && nohup .venv/bin/python main.py --listen 127.0.0.1 --port 8188 --cpu \
  > ../comfy.log 2>&1 &)
nohup python3 proxy.py > proxy.log 2>&1 &

echo "Waiting for ComfyUI..."
for i in $(seq 1 60); do
  if curl -sf http://127.0.0.1:8188/system_stats > /dev/null; then
    echo "ComfyUI is running."
    break
  fi
  sleep 2
done

echo
echo "API token (keep private, needed by the Space page):"
cat .comfy-token
echo
echo "Ports: 8188 = ComfyUI UI (keep PRIVATE), 8189 = API proxy (make PUBLIC for the Space page)."
echo "In VS Code: PORTS tab -> right-click 8189 -> Port Visibility -> Public."
echo "Your API URL will be: https://<codespace-name>-8189.app.github.dev"
echo
echo "Streaming ComfyUI log to this terminal (terminal output counts as activity,"
echo "so GitHub will not idle-stop the codespace mid-generation). Ctrl+C stops"
echo "only the log stream, not ComfyUI."
tail -f comfy.log
