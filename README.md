# Hearthside — the on-chain tavern

**Rounds with escrow, a guestbook wall, and a tip jar for the keeper — one Gno realm, fully verifiable in a browser.**

Built for the [Gnome Tavern Hackathon](https://dorahacks.io/hackathon/gnome-tavern/detail) (Gno.land on DoraHacks). Hearthside is an independent community project, not an official Gno.land service.

Code repository: https://github.com/Dgbangba/hearthside

## What it does

A tavern runs on three things: rounds, regulars, and the keeper. Hearthside puts all three on-chain:

- **Rounds (group escrow).** A host opens a round with a target amount and a payee — the keeper, a band, a friend who fronted the bill. Friends chip in GNOT, held in escrow by the realm. Chips above the remaining target are refunded in the same transaction, so a round can never collect more than its target. Once funded, the host settles and the payee receives exactly the target. If a round expires unfunded, the host cancels, or a funded round sits unsettled past a 2,000-block grace period, every contributor pulls their own contribution back. Refunds are pull-only: nobody can touch anyone else's money.
- **Guestbook.** Anyone can sign the tavern wall (280 bytes max, one signature per address every 10 blocks). Guests cheer each other's entries — once each, never their own — building a public reputation count.
- **Tip jar.** Anyone can tip the keeper. Tips are forwarded immediately once a keeper is set; before that they are held by the realm for the keeper to withdraw. Lifetime totals and a top-tippers board are public.

Everything renders on gnoweb with no wallet: open rounds, the guestbook wall, top tippers, and the realm's own bank balance next to its accounted escrow, so anyone can check the books.

## Architecture

Single realm package `hearthside` (Gno v1.8.0 toolchain, language `0.9`):

| File | Contents |
| --- | --- |
| `hearthside/doc.gno` | Package documentation (renders on gnoweb) |
| `hearthside/hearthside.gno` | State, round state machine, escrow accounting, guestbook, tip jar, getters |
| `hearthside/render.gno` | `Render` router: board, round pages, guestbook, help — all user text markdown-sanitized |
| `hearthside/hearthside_test.gno` | 12 unit tests: escrow cycles, caps, grace refunds, cooldowns, accounting invariant, render safety |
| `hearthside/filetests/z_0_filetest.gno` | End-to-end filetest: open → chip (excess refunded) → settle → sign → cheer → tip |

State lives in `avl.Tree` maps (rounds, contributions, entries, cheers, tips). The round lifecycle is a forward-only state machine: `open → funded → settled`, `open → cancelled`, `funded → refunding` (first refund after the settle grace period). Deadlines are block heights (`runtime.ChainHeight()`), so behaviour is deterministic and testable.

### Money safety

Following the Gno security guide and the official `disperse`/`wugnot` examples:

- Every mutator requires a direct user call (`cur.Previous().IsUserCall()`), so `unsafe.OriginSend()` only ever describes coins that really landed at this realm.
- Payable functions call `runtime.AssertOriginCall()` after input validation and before any state change, proving the send envelope was credited to this realm and not an aliasing realm.
- Non-payable functions reject attached coins, so stray ugnot can never get stuck.
- Payouts follow checks-effects-interactions: status and accounting are final before `banker.SendCoins` moves coins, and the realm balance is checked against accounted escrow before every payout.
- Invariant: `HeldUgnot() + HeldTips()` always equals the escrow the realm owes, and `RealmBalance()` exposes the real bank balance for public comparison. A unit test asserts the bank delta equals accounted escrow after a mixed scenario.

Amounts are ugnot throughout (1 GNOT = 1,000,000 ugnot). Targets are capped at 10^15 ugnot and contributions are capped at the remaining target, so `funded ≤ target` always holds and no addition can overflow.

## Run the tests

Requires the Gno toolchain v1.8.0 and its source tree as `GNOROOT` (the realm imports `gno.land/p/nt/avl/v0`, `ufmt/v0`, `markdown/sanitize/v0`, and test helpers, which resolve from the source tree):

```sh
curl -fsSL https://raw.githubusercontent.com/gnolang/gno/master/misc/install.sh | sh -s -- --version v1.8.0
export PATH="$HOME/.gno/bin:$PATH"
curl -fsSL -o /tmp/gno-v1.8.0.tar.gz https://github.com/gnolang/gno/archive/refs/tags/v1.8.0.tar.gz
mkdir -p ~/.gno/src && tar -xzf /tmp/gno-v1.8.0.tar.gz -C ~/.gno/src
export GNOROOT="$HOME/.gno/src/gno-1.8.0"

# gno test resolves gno.land/p/... imports from the source tree:
cp -r hearthside "$GNOROOT/examples/gno.land/r/dev/hearthside"
cd "$GNOROOT/examples/gno.land/r/dev/hearthside"
gno fmt ./...
gno lint ./...
gno test -v .
```

Expected: 12 unit tests + 1 filetest pass.

## Try it locally (no faucet needed)

```sh
cd "$GNOROOT/examples/gno.land/r/dev/hearthside"
gnodev .
```

Open http://localhost:8888 and click into `gno.land/r/dev/hearthside`. Local keys in your `gnokey` keybase are auto-funded; use the realm's Actions tab or `gnokey maketx call ... -chainid dev -remote http://localhost:26657 <key>` (see `scripts/demo.sh`).

## Deploy to the Onyx testnet

1. Create a testnet key (development only — never reuse its mnemonic for real funds):

   ```sh
   gnokey add hearthside
   gnokey list   # copy your g1... address
   ```

2. Get test GNOT: go to https://faucet.gno.land, paste your `g1...` address, select the Onyx testnet, solve the captcha, submit. Confirm it landed:

   ```sh
   gnokey query bank/balances/<your-g1-address> -remote https://rpc.onyx.testnets.gno.land:443
   ```

3. Point the module at your address namespace (must match `-pkgpath`):

   ```sh
   cd hearthside
   # Linux:
   sed -i 's|gno.land/r/dev/hearthside|gno.land/r/<your-g1-address>/hearthside|' gnomod.toml
   # macOS:
   sed -i '' 's|gno.land/r/dev/hearthside|gno.land/r/<your-g1-address>/hearthside|' gnomod.toml
   ```

4. Deploy:

   ```sh
   gnokey maketx addpkg \
     -pkgpath "gno.land/r/<your-g1-address>/hearthside" \
     -pkgdir . \
     -gas-fee 1000000ugnot -gas-wanted 100000000 \
     -max-deposit 20000000ugnot \
     -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 \
     hearthside
   ```

   The package enables a few seconds later. Browse it at `https://onyx.testnets.gno.land/r/<your-g1-address>/hearthside`. If a call right after deploy fails, wait and retry; https://gpas.latest.testnets.gno.land explains any refusal by package path.

5. Set the keeper (you, the deployer) immediately, then run the demo flow in `scripts/demo.sh`.

Deployment link (Onyx testnet, live 15 Dec 2026): https://onyx.testnets.gno.land/r/g1ekxkp9zgh059dgdn6knzwr9pvscndahygtna75/hearthside

## Function reference

| Function | What it does |
| --- | --- |
| `OpenRound(title, payee, targetUgnot, durationBlocks)` | Open a round; optional first chip attached; excess refunded. Returns round id. |
| `ChipIn(roundID)` | Chip in (attach ugnot); capped at remaining target, excess refunded. Returns accepted amount. |
| `SettleRound(roundID)` | Host only, once funded: payee receives exactly the target. |
| `CancelRound(roundID)` | Host only, while open: opens refunds. |
| `Refund(roundID)` | Pull your own contribution back when refunds are open. Returns amount. |
| `SignGuestbook(message)` | Sign the wall (≤280 bytes, 10-block cooldown per address). Returns entry id. |
| `Cheer(entryID)` | Cheer someone else's entry, once each. Returns new count. |
| `TipKeeper()` | Tip the keeper (attach ugnot); forwarded immediately once a keeper is set. |
| `SetKeeper(keeper)` | Deployer only: set/rotate the keeper. |
| `WithdrawTips()` | Keeper only: withdraw tips held before the keeper was set. |
| `Render(path)` | gnoweb board: `""`, `rounds`, `round/<id>`, `guestbook`, `entry/<id>`, `help`. |

Read-only getters: `Keeper()`, `Deployer()`, `HeldUgnot()`, `HeldTips()`, `TotalTips()`, `TipCount()`, `RoundCount()`, `EntryCount()`, `ContributionOf(id, who)`, `CheersOf(id)`, `RoundStatus(id)`, `GetRound(id)`, `GetEntry(id)`, `RealmBalance()`.

## Roadmap

- Mainnet deploy with a named namespace, plus a small web frontend over the same realm (the realm already renders everything needed).
- Recurring rounds (weekly stew night), round categories, and keeper-verified "house rounds".
- GRC20 chip support alongside ugnot.

## License

MIT. See `LICENSE`.
