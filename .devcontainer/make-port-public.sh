#!/usr/bin/env bash
set -Eeuo pipefail

PORT="443"
LOG="/tmp/g2ray-port-public.log"

echo "===== make port public $(date -Is) =====" | tee -a "$LOG"
echo "Codespace: ${CODESPACE_NAME:-unknown}" | tee -a "$LOG"

if [ -z "${CODESPACE_NAME:-}" ]; then
  echo "CODESPACE_NAME is empty. Cannot set port visibility." | tee -a "$LOG"
  exit 0
fi

for i in $(seq 1 30); do
  echo "Attempt $i: setting port $PORT to public..." | tee -a "$LOG"

  if gh codespace ports visibility "${PORT}:public" -c "$CODESPACE_NAME" >> "$LOG" 2>&1; then
    echo "Port $PORT is now public." | tee -a "$LOG"
    gh codespace ports -c "$CODESPACE_NAME" | tee -a "$LOG" || true
    exit 0
  fi

  echo "Not ready yet. Waiting 5 seconds..." | tee -a "$LOG"
  sleep 5
done

echo "Failed to set port $PORT public after retries." | tee -a "$LOG"
exit 0
