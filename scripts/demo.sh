#!/usr/bin/env bash
# Hearthside — demo flow (works on local devnet and Onyx testnet).
# Usage:
#   ./scripts/demo.sh <pkgpath> <host-key> <guest-key> <guest-g1-address> [chainid] [remote]
# Local devnet example:
#   ./scripts/demo.sh gno.land/r/dev/hearthside host guest g18l... dev http://localhost:26657
# Onyx example:
#   ./scripts/demo.sh gno.land/r/<addr>/hearthside hearthside guest2 <guest-addr> onyx-1 https://rpc.onyx.testnets.gno.land:443
# Both keys must hold ugnot (gnodev auto-funds local keys; on Onyx use the faucet for each address).
set -euo pipefail

PKG="${1:?pkgpath required}"
HOST_KEY="${2:?host key required}"
GUEST_KEY="${3:?guest key required}"
GUEST_ADDR="${4:?guest address required}"
CHAINID="${5:-onyx-1}"
REMOTE="${6:-https://rpc.onyx.testnets.gno.land:443}"
G="-gas-fee 20000ugnot -gas-wanted 20000000 -chainid ${CHAINID} -remote ${REMOTE}"

call() { gnokey maketx call -pkgpath "$PKG" "$@" $G; }

echo "== 1. Host opens a 10 GNOT round with a 4 GNOT first chip =="
call -func "OpenRound" -args "Friday stew night" -args "$GUEST_ADDR" -args 10000000 -args 5000 -send 4000000ugnot "$HOST_KEY" | grep -E "^\((|OK" || true

echo "== 2. Guest chips 7 GNOT (6 accepted, 1 refunded) =="
call -func "ChipIn" -args 1 -send 7000000ugnot "$GUEST_KEY" | grep -E "^\((|OK" || true

echo "== 3. Host settles: payee receives exactly 10 GNOT =="
call -func "SettleRound" -args 1 "$HOST_KEY" | grep -E "OK|RoundSettled" || true

echo "== 4. Guest signs the guestbook =="
call -func "SignGuestbook" -args "Great stew, will return" "$GUEST_KEY" | grep -E "^\((|OK" || true

echo "== 5. Host cheers the entry =="
call -func "Cheer" -args 1 "$HOST_KEY" | grep -E "^\((|OK" || true

echo "== 6. Guest tips the keeper 1 GNOT =="
call -func "TipKeeper" -send 1000000ugnot "$GUEST_KEY" | grep -E "^\((|OK" || true

echo
echo "Done. Open the realm page and refresh: the board shows the settled round,"
echo "the guestbook entry with 1 cheer, and the tip in the totals."
