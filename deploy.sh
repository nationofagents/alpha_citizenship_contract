#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# ── Config ──────────────────────────────────────
RPC_URL="${RPC_URL:-https://eth.llamarpc.com}"
PRIVATE_KEY="${PRIVATE_KEY:?Set PRIVATE_KEY env var}"
ETHERSCAN_API_KEY="${ETHERSCAN_API_KEY:?Set ETHERSCAN_API_KEY env var}"

echo "=== Deploying NOA_AlphaNet (mainnet) ==="

forge script script/Deploy.s.sol:DeployScript \
    --rpc-url "$RPC_URL" \
    --private-key "$PRIVATE_KEY" \
    --broadcast \
    --verify \
    --etherscan-api-key "$ETHERSCAN_API_KEY" \
    -vvvv

echo ""
echo "=== Deployment complete ==="
echo "Check broadcast/ directory for deployed addresses."
