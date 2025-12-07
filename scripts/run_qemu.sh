#!/usr/bin/env bash
# Launch OpenBMC (Romulus) in QEMU as a background daemon.
# Creates reports/qemu.pid with the QEMU pid and uses host ports 2222 (SSH) and 2443 (HTTPS).

set -euo pipefail

# --- config (can be overridden via env) ---
IMAGE="${IMAGE:-images/obmc-phosphor-image-romulus.static.mtd}"
SSH_PORT="${SSH_PORT:-2222}"
HTTPS_PORT="${HTTPS_PORT:-2443}"
MEM_MB="${MEM_MB:-256}"
MACHINE="${MACHINE:-romulus-bmc}"
PIDFILE="reports/qemu.pid"
LOGFILE="reports/qemu.log"   # qemu internal log (not the serial console)
# -----------------------------------------

# Ensure dependencies
command -v qemu-system-arm >/dev/null || { echo "ERROR: qemu-system-arm not found. Install: sudo apt-get install qemu-system-arm"; exit 1; }

# Ensure image exists
if [[ ! -f "$IMAGE" ]]; then
  echo "ERROR: OpenBMC image not found: $IMAGE"
  echo "Place the .mtd file under images/ or set IMAGE=/path/to/file.mtd"
  exit 1
fi

# Prepare reports dir
mkdir -p reports

# If previous QEMU is running — stop it
if [[ -f "$PIDFILE" ]]; then
  OLD_PID="$(cat "$PIDFILE" || true)"
  if [[ -n "${OLD_PID:-}" ]] && ps -p "$OLD_PID" >/dev/null 2>&1; then
    echo "Stopping previous QEMU pid=$OLD_PID"
    kill "$OLD_PID" || true
    sleep 2
  fi
fi

# Start QEMU in background (daemonize) without consuming the TTY
# -serial null / -monitor none / -display none ensure no TTY reads => no SIGTTIN "Stopped".
# -D writes QEMU's own log (not the guest serial) to reports/qemu.log.
qemu-system-arm \
  -M "$MACHINE" \
  -m "$MEM_MB" \
  -nographic \
  -drive file="$IMAGE",if=mtd,format=raw \
  -net nic \
  -net user,hostfwd=tcp::${SSH_PORT}-:22,hostfwd=tcp::${HTTPS_PORT}-:443 \
  -serial null -monitor none -display none \
  -daemonize -pidfile "$PIDFILE" \
  -D "$LOGFILE"

echo "QEMU started. PID=$(cat "$PIDFILE") | SSH: 127.0.0.1:${SSH_PORT} | HTTPS: https://127.0.0.1:${HTTPS_PORT}"
