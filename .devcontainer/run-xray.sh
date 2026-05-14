#!/usr/bin/env bash
set -Eeuo pipefail

LOG="/tmp/g2ray-xray.log"
PID="/tmp/g2ray-xray.pid"
CFG="/etc/config.json"

start_xray() {
  echo "===== G2Ray startup $(date -Is) =====" | tee -a "$LOG"

  if pgrep -x xray >/dev/null 2>&1; then
    echo "Xray is already running:" | tee -a "$LOG"
    pgrep -af xray | tee -a "$LOG"
    return 0
  fi

  rm -f "$PID"

  echo "Starting Xray with config: $CFG" | tee -a "$LOG"

  nohup /usr/local/bin/xray -c "$CFG" >> "$LOG" 2>&1 &
  echo $! > "$PID"

  sleep 2

  if kill -0 "$(cat "$PID")" 2>/dev/null; then
    echo "Xray started successfully with PID $(cat "$PID")" | tee -a "$LOG"
  else
    echo "Xray failed to start. Last log lines:" | tee -a "$LOG"
    tail -80 "$LOG"
    exit 1
  fi
}

attach_logs() {
  start_xray

  echo
  echo "======================================================"
  echo "G2Ray/Xray is running."
  echo "Keep this terminal open."
  echo "Real connection logs will appear below."
  echo "Those real logs can help prevent idle timeout while traffic exists."
  echo "======================================================"
  echo

  tail -n 80 -F "$LOG"
}

case "${1:-attach}" in
  start)
    start_xray
    ;;
  attach)
    attach_logs
    ;;
  *)
    echo "Usage: $0 {start|attach}"
    exit 2
    ;;
esac
