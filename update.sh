#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# ── Config ──────────────────────────────────────
RPC_URL="${RPC_URL:-https://eth.llamarpc.com}"
PRIVATE_KEY="${PRIVATE_KEY:?Set PRIVATE_KEY env var}"
ETHERSCAN_API_KEY="${ETHERSCAN_API_KEY:?Set ETHERSCAN_API_KEY env var}"
PROXY_ADDRESS="${PROXY_ADDRESS:?Set PROXY_ADDRESS env var (the proxy address from initial deploy)}"

echo "=== Upgrading NOA_AlphaNet (mainnet) ==="
echo "Proxy: $PROXY_ADDRESS"

PROXY_ADDRESS="$PROXY_ADDRESS" forge script script/Upgrade.s.sol:UpgradeScript \
    --rpc-url "$RPC_URL" \
    --private-key "$PRIVATE_KEY" \
    --broadcast \
    --verify \
    --etherscan-api-key "$ETHERSCAN_API_KEY" \
    -vvvv

echo ""
echo "=== Upgrade complete ==="
