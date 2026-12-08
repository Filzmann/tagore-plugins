#!/usr/bin/env bash
set -euo pipefail

workspace="$(cd "$(dirname "$0")/.." && pwd)"

echo "=== Vendored shared libs sync ==="
"$workspace/scripts/sync-vendored-libs" --check
echo "Vendored libs sync: OK"
