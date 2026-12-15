# Hearthside — build evidence (6 Dec 2026)

Honest record of what was verified locally. Testnet deployment has NOT happened yet (needs the user's faucet captcha + key).

## Toolchain

- Gno v1.8.0 official binaries (`gno`, `gnokey`, `gnodev`, `gnoweb`) installed via the official installer; source tarball v1.8.0 used as `GNOROOT`.
- Note: standalone `gno test` inside the project folder fails to resolve `gno.land/p/nt/...` imports (they resolve from the Gno source tree / chain). Tests were run with the package copied into the source tree at `examples/gno.land/r/dev/hearthside`, which is the documented route in the README. On an unrestricted machine the same imports also resolve from chain at deploy time; `addpkg` uploads only this package.

## Tests

`gno fmt ./...` clean, `gno lint ./...` clean, `gno test -v .`:

```
=== RUN   TestOpenRoundWithChipAndExcessRefund        --- PASS
=== RUN   TestChipInCapsAtTarget                      --- PASS
=== RUN   TestSettlePaysPayee                         --- PASS
=== RUN   TestCancelAndRefund                         --- PASS
=== RUN   TestExpiredRoundRefund                      --- PASS
=== RUN   TestFundedGraceRefund                       --- PASS
=== RUN   TestOpenRoundValidation                     --- PASS
=== RUN   TestGuestbookAndCheers                      --- PASS
=== RUN   TestTipJarHeldThenWithdraw                  --- PASS
=== RUN   TestNonPayableRejectsCoins                  --- PASS
=== RUN   TestRenderPages                             --- PASS
=== RUN   TestAccountingInvariant                     --- PASS
=== RUN   ./z_0_filetest.gno                          --- PASS (gas: 11557680, storage: +11195b)
ok
```

Two real bugs were caught and fixed during testing:
1. `runtime.AssertOriginCall()` counts call frames, so calling it inside a helper broke both tests and the frame budget. It is now called directly in each payable exported function, after input validation and before any state change.
2. In the unit-test VM, `init` has no user previous, so the captured deployer is the zero address. `SetKeeper` now claims the deployer role on first use only when init captured nobody (on-chain, init captures the `addpkg` signer — confirmed on the local devnet, where a non-deployer `SetKeeper` correctly aborted).

## Local devnet end-to-end (gnodev, chainid `dev`)

Real transactions against a local chain, two keys (host `g184g3d705ggwle3r8yfezke8lrsxrp2wxeljxns`, guest/payee `g18l2zmdn7k6ghkljdrzkag2zh4tk2lqf6982vtq` — throwaway dev keys, mnemonics not recorded):

- `OpenRound("Friday stew night", guest, 10 GNOT, 5000)` with 4 GNOT attached → round `1`, `RoundOpened` event (deadline height 5002). First attempt with `-gas-wanted 5000000` ran out of gas (used 7,621,335); demo scripts use `-gas-wanted 20000000 -gas-fee 20000ugnot`.
- `ChipIn(1)` with 7 GNOT → returned `6000000` accepted (1 GNOT excess refunded).
- `SettleRound(1)` → `RoundSettled`, payee received exactly `10000000ugnot`.
- `SignGuestbook("Great stew, will return")` → entry `1`; `Cheer(1)` → `1`.
- `SetKeeper` by the host key → correctly aborted `only the deployer may set the keeper` (gnodev's loader account is the deployer there).
- `TipKeeper()` with 1 GNOT → held (no keeper set on devnet): realm balance `1000000ugnot` == held tips.
- gnoweb rendering verified by HTTP fetch: home board showed 1 round / 1 entry / 1 GNOT tip / escrow 0 after settle; round page showed settled status and contributors 4 + 6 GNOT. A cosmetic fix followed (settled rounds now display the target as funded, not 0%), re-tested green.

## Not yet done (user steps)

- Onyx testnet deployment (needs user key + faucet hCaptcha).
- Public GitHub repo, demo video, DoraHacks submission.
- Exact commands and Lagos deadlines for all of these are in `SUBMISSION.md`.

## Onyx deploy attempt 15 Dec 2026

- Faucet confirmed on-chain: host g184g3d705ggwle3r8yfezke8lrsxrp2wxeljxns balance 100000000ugnot (100 GNOT), account 10397 seq 0, via RPC abci_query bank/balances.
- gnokey direct TLS to rpc.onyx fails via VM proxy; workaround verified: local relay 127.0.0.1:8791 forwarding to RPC, gnokey -remote tcp://127.0.0.1:8791 queries succeed.
- BLOCKER: host/guest key password not recorded and not in common/documented list tried; signing fails "invalid account password". 100 GNOT stranded on host until password recovered.
- Fresh deployer key created: deployer = g1ekxkp9zgh059dgdn6knzwr9pvscndahygtna75 (password in local .deployer-password, mode 600, not in repo). Needs faucet 100 GNOT (Onyx) — then deploy path gno.land/r/g1ekxkp9zgh059dgdn6knzwr9pvscndahygtna75/hearthside via relay route above.
- gnomod.toml currently points at host path; update to deployer path before addpkg.
- No mainnet, no spend, realm NOT yet deployed on Onyx.

## Onyx deployment CONFIRMED 15 Dec 2026

- Faucet: 100 GNOT to deployer g1ekxkp9zgh059dgdn6knzwr9pvscndahygtna75 (balance query 100000000ugnot before deploy, 99000000ugnot after addpkg deposit/fee).
- gnomod module updated to gno.land/r/g1ekxkp9zgh059dgdn6knzwr9pvscndahygtna75/hearthside.
- addpkg via relay 127.0.0.1:8791: OK, tx 432Zgebv5qGSoXeBOOTN5UU8xdNx7Q0h2DcLtzjq06U=, height 1877906.
- GPAS activation lag: immediate SetKeeper panicked package-not-found and render 404; ~1 minute later render 200.
- SetKeeper retry OK: tx NmLR5mVvrOSuIuVA1euOFvgQ/HFgNGusN87dzXldhWQ=, height 1877920, KeeperSet event.
- Live: https://onyx.testnets.gno.land/r/g1ekxkp9zgh059dgdn6knzwr9pvscndahygtna75/hearthside render verified with keeper address, 0 rounds/entries/tips.
