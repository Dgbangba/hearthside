#!/usr/bin/env bash
# Hearthside — Onyx testnet deploy helper.
# Usage:
#   ./scripts/deploy.sh <your-g1-address> <key-name>
# Prereqs: gno/gnokey v1.8.0 on PATH, key funded from https://faucet.gno.land (Onyx).
set -euo pipefail

ADDR="${1:?usage: deploy.sh <your-g1-address> <key-name>}"
KEY="${2:?usage: deploy.sh <your-g1-address> <key-name>}"
PKG="gno.land/r/${ADDR}/hearthside"
RPC="https://rpc.onyx.testnets.gno.land:443"

cd "$(dirname "$0")/../hearthside"

echo "== Balance check =="
gnokey query "bank/balances/${ADDR}" -remote "$RPC"

echo "== Pointing gnomod.toml at ${PKG} =="
if [ "$(uname)" = "Darwin" ]; then
  sed -i '' "s|gno.land/r/dev/hearthside|${PKG}|; s|gno.land/r/g1[0-9a-z]*/hearthside|${PKG}|" gnomod.toml
else
  sed -i "s|gno.land/r/dev/hearthside|${PKG}|; s|gno.land/r/g1[0-9a-z]*/hearthside|${PKG}|" gnomod.toml
fi
grep module gnomod.toml

echo "== Deploying =="
gnokey maketx addpkg \
  -pkgpath "$PKG" \
  -pkgdir . \
  -gas-fee 1000000ugnot -gas-wanted 100000000 \
  -max-deposit 20000000ugnot \
  -chainid onyx-1 -remote "$RPC" \
  "$KEY"

echo
echo "Deployed. Browse: https://onyx.testnets.gno.land/r/${ADDR}/hearthside"
echo "Next: set the keeper immediately:"
echo "  gnokey maketx call -pkgpath \"$PKG\" -func \"SetKeeper\" -args \"${ADDR}\" -gas-fee 20000ugnot -gas-wanted 20000000 -chainid onyx-1 -remote $RPC $KEY"
