#!/usr/bin/env bash
set -euo pipefail
if [ -f reports/qemu.pid ]; then
  PID=$(cat reports/qemu.pid || true)
  if [ -n "${PID:-}" ] && ps -p "$PID" >/dev/null 2>&1; then
    echo "Stopping QEMU pid=$PID"
    kill "$PID" || true
    sleep 2
  fi
fi
