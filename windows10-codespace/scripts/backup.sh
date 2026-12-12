#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p backups
stamp="$(date -u +%Y%m%d-%H%M%S)"
archive="backups/windows-storage-${stamp}.tar.gz"

# Resolve the Compose-managed volume currently attached to /storage.
volume="$(docker inspect windows10 --format '{{range .Mounts}}{{if eq .Destination "/storage"}}{{.Name}}{{end}}{{end}}' 2>/dev/null || true)"
if [ -z "$volume" ]; then
  echo "Could not find the running/stopped windows10 container's /storage volume."
  echo "Start the VM once with ./scripts/start.sh, then retry."
  exit 1
fi

echo "Backing up volume: $volume"
echo "This can take a long time and the archive may be large."
docker run --rm \
  -v "${volume}:/source:ro" \
  -v "$PWD/backups:/backup" \
  alpine:3.20 \
  sh -c "cd /source && tar -czf '/backup/$(basename "$archive")' ."

echo "Backup created: $archive"
echo "Copy this archive somewhere outside the Codespace for protection if the Codespace is deleted."
