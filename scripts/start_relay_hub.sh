#!/usr/bin/env bash
set -euo pipefail

export DOCKER_HOST="${DOCKER_HOST:-unix://$HOME/.orbstack/run/docker.sock}"
LOG_FILE="/tmp/cloudflared_n8n.log"

echo "1) Checking n8n container..."
if ! docker ps --format '{{.Names}}' | grep -qx 'n8n'; then
  docker start n8n >/dev/null
  echo "   Started n8n container."
else
  echo "   n8n is already running."
fi

echo "2) Checking Ollama (localhost:11434)..."
if ! curl -sf http://127.0.0.1:11434/api/tags >/dev/null; then
  echo "   WARNING: Ollama is not responding on port 11434. Open the Ollama app first."
else
  echo "   Ollama is online."
fi

echo "3) Starting Cloudflare Quick Tunnel -> http://localhost:5678 ..."
pkill -f "cloudflared tunnel --url http://localhost:5678" 2>/dev/null || true
rm -f "$LOG_FILE"
nohup cloudflared tunnel --url http://localhost:5678 --logfile "$LOG_FILE" >/dev/null 2>&1 &

for _ in $(seq 1 20); do
  URL="$(grep -oE 'https://[a-zA-Z0-9-]+\.trycloudflare\.com' "$LOG_FILE" 2>/dev/null | head -n 1 || true)"
  if [[ -n "$URL" ]]; then
    echo ""
    echo "============================================================"
    echo "Relay Webhook URL: ${URL}/webhook/command-chat"
    echo "============================================================"
    echo "Tip: Keep Mac awake while away with: caffeinate -dimsu &"
    exit 0
  fi
  sleep 1
done

echo "Could not read tunnel URL from $LOG_FILE within 20s."
exit 1
