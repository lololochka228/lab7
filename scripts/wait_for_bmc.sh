#!/usr/bin/env bash
set -euo pipefail

URL="${1:-https://127.0.0.1:2443}"
TIMEOUT="${2:-420}"

echo "Waiting for BMC HTTPS ${URL} up to ${TIMEOUT}s..."
end=$((SECONDS+TIMEOUT))
while [ $SECONDS -lt $end ]; do
  if curl -sk --connect-timeout 2 "${URL}/redfish/v1" | grep -qi 'RedfishVersion'; then
    echo "BMC is up."
    exit 0
  fi
  sleep 3
done

echo "ERROR: BMC didn't become ready in ${TIMEOUT}s"
exit 1
