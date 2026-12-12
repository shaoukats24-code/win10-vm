#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
docker compose down
echo "Windows VM stopped. Its named Docker volume is retained in this Codespace."
