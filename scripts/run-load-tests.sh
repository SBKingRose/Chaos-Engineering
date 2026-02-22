#!/usr/bin/env bash
# Run k6 load tests. Set BASE_URL for target endpoint.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BASE_URL="${BASE_URL:-http://localhost:8080}"

echo "[load] Running k6 basic load (BASE_URL=$BASE_URL)"
BASE_URL="$BASE_URL" k6 run "$REPO_ROOT/load-tests/k6/basic-load.js"

echo "[load] Running k6 stress+spike (BASE_URL=$BASE_URL)"
BASE_URL="$BASE_URL" k6 run "$REPO_ROOT/load-tests/k6/stress-and-spike.js"
