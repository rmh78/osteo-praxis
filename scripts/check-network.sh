#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
matches=$(grep -R -n -E 'URLSession|import Network\b|PrivateCloudCompute|NWConnection|URLRequest' \
  --include='*.swift' OsteoPraxis OsteoPraxisTests OsteoPraxisUITests || true)
if [ -n "$matches" ]; then
  printf '%s\n' "$matches"
  echo "network guard failed. v1 has an empty allow-list."
  exit 1
fi
echo "network guard passed"
