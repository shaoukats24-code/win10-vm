#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

archive="${1:-}"
if [ -z "$archive" ] || [ ! -f "$archive" ]; then
  echo "Usage: ./scripts/restore.sh backups/windows-storage-YYYYMMDD-HHMMSS.tar.gz"
  exit 1
fi

if docker ps --format '{{.Names}}' | grep -qx windows10; then
  echo "Stop the Windows VM first: ./scripts/stop.sh"
  exit 1
fi

volume="$(docker volume ls --format '{{.Name}}' | grep -E '(^|_)windows-data$' | head -n1 || true)"
if [ -z "$volume" ]; then
  echo "No Compose Windows storage volume found. Run ./scripts/start.sh once, then stop it and retry."
  exit 1
fi

echo "WARNING: this overwrites files in volume '$volume'."
read -r -p "Type RESTORE to continue: " confirm
[ "$confirm" = "RESTORE" ] || { echo "Cancelled."; exit 1; }

docker run --rm \
  -v "${volume}:/target" \
  -v "$PWD/$(dirname "$archive"):/backup:ro" \
  alpine:3.20 \
  sh -c "find /target -mindepth 1 -maxdepth 1 -exec rm -rf {} + && tar -xzf '/backup/$(basename "$archive")' -C /target"

echo "Restore complete. Start the VM with ./scripts/start.sh"
