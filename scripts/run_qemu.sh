set -euo pipefail

IMAGE="${IMAGE:-images/obmc-phosphor-image-romulus.static.mtd}"
SSH_PORT="${SSH_PORT:-2222}"
HTTPS_PORT="${HTTPS_PORT:-2443}"
MEM_MB="${MEM_MB:-256}"
MACHINE="${MACHINE:-romulus-bmc}"
PIDFILE="reports/qemu.pid"
LOGFILE="reports/qemu.log"  

command -v qemu-system-arm >/dev/null || { echo "ERROR: qemu-system-arm not found. Install: sudo apt-get install qemu-system-arm"; exit 1; }

if [[ ! -f "$IMAGE" ]]; then
  echo "ERROR: OpenBMC image not found: $IMAGE"
  echo "Place the .mtd file under images/ or set IMAGE=/path/to/file.mtd"
  exit 1
fi

mkdir -p reports

if [[ -f "$PIDFILE" ]]; then
  OLD_PID="$(cat "$PIDFILE" || true)"
  if [[ -n "${OLD_PID:-}" ]] && ps -p "$OLD_PID" >/dev/null 2>&1; then
    echo "Stopping previous QEMU pid=$OLD_PID"
    kill "$OLD_PID" || true
    sleep 2
  fi
fi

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
