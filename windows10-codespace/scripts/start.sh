#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

echo "Checking Docker..."
docker info >/dev/null

if [ -e /dev/kvm ]; then
  echo "KVM device detected. Hardware acceleration may be available."
else
  echo "WARNING: /dev/kvm is not available."
  echo "The VM may use slow software emulation or may not start in this Codespace."
fi

echo "Starting Windows 10 VM..."
docker compose up -d
echo
echo "Container status:"
docker compose ps
echo
echo "Open the forwarded port 8006 in the Codespaces Ports tab."
echo "First boot downloads Windows and can take a while."
