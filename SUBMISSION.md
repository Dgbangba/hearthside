# Hearthside — Gnome Tavern Hackathon submission pack

Hackathon: Gnome Tavern Hackathon (Gno.land on DoraHacks) — https://dorahacks.io/hackathon/gnome-tavern/detail
Deadline: **Friday 18 December 2026, 02:00 Lagos time** (01:00 UTC). Internal targets: deploy by Wed 16 Dec, video + submit by Thu 17 Dec evening Lagos.

## Rules verified (6 Dec 2026)

Sources: DoraHacks listing summaries on CompeteHub and DevGrantsDaily (the DoraHacks detail page itself could not be fetched by the research tool; both summaries mirror the listing and agree with each other), plus Gno.land docs for deployment specifics. Re-confirm on the DoraHacks page at sign-in.

- **Prize pool:** $40,000 in GNOT — $10,000 upfront (1st $2,000; 2nd $1,000; 14 Builder Awards of $500) + up to $30,000 Builder Retention Prizes (up to 4x over 6 months for winners who keep building; retention checks include mainnet liveness, releases, users, transactions, community).
- **Themes/tracks:** none required — build anything real on the Gno.land testnet: a dApp, realm, developer tool, or demo.
- **Deliverables:** (1) live deployment on the Gno.land testnet with link; (2) public code repository with a genuine Gno realm/package; (3) README; (4) demo video of the working project; (5) short description.
- **Judging:** technical quality 40%, user appeal 20%, creativity 20%, documentation & demo 20%.
- **Eligibility:** individuals and teams worldwide, 18+, subject to sanctions/restricted-jurisdiction screening. Nigeria is not a sanctioned/restricted jurisdiction for this listing.
- **KYC:** builders may stay pseudonymous; identity checks apply only to winners, before payout. Prizes paid in GNOT (USDC possible where law/compliance requires).
- **AI-built entries:** no AI ban or AI-disclosure rule appears in the listing summaries. Nothing in the rules prohibits AI-assisted development; the deliverables (working testnet deployment, genuine Gno code, demo) are what is judged.
- **Naming:** project names must not use the "Gno" prefix or official-looking branding. "Hearthside" complies.
- **Pre-existing projects:** allowed if they meet the requirements; one upfront prize per project. Hearthside was built fresh for this hackathon.
- **IP:** no equity, IP assignment, or exclusivity.

## Copy-paste DoraHacks submission text

**Project name**

```
Hearthside — the on-chain tavern
```

**Tagline / short description**

```
Rounds with escrow, a guestbook wall, and a tip jar for the keeper — one Gno realm, fully verifiable in a browser.
```

**Full description**

```
Hearthside is an on-chain tavern built as a single Gno realm. It does three things a real tavern does, with the money handled by escrow instead of trust:

1. Rounds (group escrow). A host opens a round with a target amount and a payee — the keeper, a band, a friend who fronted the bill. Friends chip in GNOT, which the realm holds in escrow. Chips above the remaining target are refunded in the same transaction, so a round can never collect more than its target. Once funded, the host settles and the payee receives exactly the target. If a round expires unfunded, the host cancels, or a funded round sits unsettled past a 2,000-block grace period, every contributor pulls their own contribution back. Refunds are pull-only: nobody can touch anyone else's money.

2. Guestbook. Anyone can sign the tavern wall (280 bytes max, one signature per address every 10 blocks). Guests cheer each other's entries — once each, never their own — building a public reputation count.

3. Tip jar. Anyone can tip the keeper. Tips are forwarded immediately once a keeper is set; before that they are held by the realm for the keeper to withdraw. Lifetime totals and a top-tippers board are public.

Everything renders on gnoweb with no wallet: open rounds, the guestbook wall, top tippers, and the realm's own bank balance next to its accounted escrow, so anyone can check the books.

Technical highlights:
- Forward-only round state machine (open → funded → settled / cancelled / refunding) with block-height deadlines.
- Money safety per the Gno security guide: direct-user-call guard on every mutator, runtime.AssertOriginCall() before trusting the send envelope, non-payable functions reject attached coins, checks-effects-interactions payouts with a balance-vs-escrow check.
- Accounting invariant: HeldUgnot() + HeldTips() always equals the escrow owed; RealmBalance() exposes the real bank balance for public comparison.
- 12 unit tests + 1 end-to-end filetest, all passing (gno test), covering escrow cycles, target caps with excess refunds, grace-period refunds, guestbook cooldowns/cheers, tip forwarding/withdrawal, the accounting invariant, and markdown-injection safety in Render.
- All user text is markdown-sanitized before rendering; Render never panics on bad paths.

Roadmap: mainnet deploy with a named namespace, recurring rounds, GRC20 chip support, and a small web frontend over the same realm.
```

**Links to paste**

- Code repository: https://github.com/Dgbangba/hearthside
- Live deployment (Onyx testnet): https://onyx.testnets.gno.land/r/g1ekxkp9zgh059dgdn6knzwr9pvscndahygtna75/hearthside
- Demo video: https://youtu.be/SUzz5WGjC30

## Demo video script (2–3 minutes)

Record your screen with voiceover (or captions). Keep the realm page and a terminal side by side.

1. **(0:00–0:20) Intro.** Show the realm page. Say: "This is Hearthside, an on-chain tavern on Gno.land. Rounds with escrow, a guestbook, and a tip jar — all in one realm, all verifiable in the browser."
2. **(0:20–0:50) Open a round.** Run `OpenRound` (Actions tab or gnokey): title "Friday stew night", payee = guest address, target 10 GNOT, attach 4 GNOT. Refresh: the round appears under Open rounds, 4 of 10 funded.
3. **(0:50–1:20) Chip in past the target.** As the guest, `ChipIn` 7 GNOT. Point out the return value: 6 GNOT accepted, 1 refunded instantly — the round can never over-collect. Open the round page: progress bar full, contributors listed.
4. **(1:20–1:45) Settle.** As host, `SettleRound`. Show the payee balance increase by exactly 10 GNOT (gnokey query or explorer) and the round status flip to settled.
5. **(1:45–2:10) Guestbook + cheer.** Guest signs "Great stew, will return"; host cheers it. Refresh the board: entry on the wall with 1 cheer.
6. **(2:10–2:30) Tip jar + books.** Guest tips 1 GNOT. Show the board totals and the realm bank balance matching accounted escrow. Close: "Escrow, refunds, and reputation — enforced by the realm, checkable by anyone. Code and tests are in the repo."

Upload to YouTube (public or unlisted) and paste the link into the submission.

## Exact user steps (with Lagos deadlines)

Hard deadline: **Fri 18 Dec 2026, 02:00 Lagos**. Do these in order; steps 1–6 by **Wed 16 Dec**, steps 7–9 by **Thu 17 Dec evening**.

1. **DoraHacks sign-in (10 min).** Go to https://dorahacks.io/hackathon/gnome-tavern/detail, sign in (or create your account), and register for the hackathon. Re-check the rules on the page against "Rules verified" above.
2. **Install the toolchain (15 min).** On your PC (Windows: use WSL): run the install commands in README "Run the tests". Verify: `gno version && gnokey version`.
3. **Create your testnet key (5 min).** `gnokey add hearthside` — save the 24-word mnemonic offline (testnet only; never reuse for real funds). `gnokey list` and copy your `g1...` address. Also create a second key for the demo guest: `gnokey add guest2`.
4. **Faucet (5 min, needs your captcha).** Go to https://faucet.gno.land, paste your `g1...` address, select the Onyx testnet, solve the hCaptcha, submit. Repeat for the `guest2` address. Confirm both balances: `gnokey query bank/balances/<address> -remote https://rpc.onyx.testnets.gno.land:443`.
5. **Deploy (5 min).** From the repo folder: `./scripts/deploy.sh <your-g1-address> hearthside`. Then open https://onyx.testnets.gno.land/r/g1ekxkp9zgh059dgdn6knzwr9pvscndahygtna75/hearthside — the tavern board should render. If the page lags, wait a minute and retry (package approval: https://gpas.latest.testnets.gno.land).
6. **Set the keeper + demo run (10 min).** Run the SetKeeper command printed by deploy.sh, then `./scripts/demo.sh gno.land/r/<your-g1-address>/hearthside hearthside guest2 <guest2-address>`. Refresh the realm page and confirm: settled round, guestbook entry with 1 cheer, tip in totals. Copy your deployment link into README ("Deployment link" line).
7. **Public repo (10 min).** Create a public GitHub repo named `hearthside`, then from the project folder:
   ```sh
   git init && git add . && git commit -m "Hearthside: on-chain tavern realm for Gnome Tavern Hackathon"
   git branch -M main
   git remote add origin https://github.com/<your-username>/hearthside.git
   git push -u origin main
   ```
8. **Demo video (30 min).** Record per the script above, upload to YouTube, copy the link.
9. **Submit on DoraHacks (10 min).** Open the hackathon page → submit BUIDL. Paste the project name, tagline, full description, repo link, deployment link, and video link from this file. Submit before **Fri 18 Dec 2026, 02:00 Lagos** — aim for Thu 17 Dec evening.

If you win: identity checks apply before payout, and retention prizes (up to 4x) require continued building over 6 months (mainnet liveness, releases, users). Decide then whether to pursue them.

## URGENT UPDATE 15 Dec 2026 — mainnet required (official DoraHacks page, crawled 14 Dec)

- As of 11 Dec, builds must ALSO be deployed on Gno.land **mainnet** by Fri 18 Dec 02:00 Lagos (01:00 UTC), mainnet link at top of BUIDL Details.
- Second/final GNOT batch: sent by Wed 16 Dec 14:00 Lagos to builds passing GPAS + initial screening **by Wed 16 Dec 02:00 Lagos**. After that, mainnet GNOT is on us (spend — needs user approval; do not buy without asking).
- Therefore testnet deploy + DoraHacks BUIDL submission must happen TODAY 15 Dec, not 17 Dec.
- Deployer key already exists locally: `host` = g184g3d705ggwle3r8yfezke8lrsxrp2wxeljxns (unfunded on Onyx at 15 Dec check); guest = g18l2zmdn7k6ghkljdrzkag2zh4tk2lqf6982vtq.
- Blockers needing live browser (parent): (1) faucet.gno.land reCAPTCHA claim 100 GNOT to host address (Onyx); (2) create public GitHub repo Dgbangba/hearthside (404 at check) + push; (3) DoraHacks sign-in/register + submit BUIDL with testnet link, repo, video; (4) demo video record/upload.
- Nigeria eligibility: official terms exclude only comprehensively sanctioned countries (Cuba, Iran, North Korea, Syria, Crimea/Donetsk/Luhansk) — Nigeria eligible, 18+, pseudonymous OK, winner KYC before payout (by 22 Dec or payout delayed).

## Deploy status 15 Dec 2026 (honest)

Realm NOT yet live on Onyx: host key (100 GNOT funded) password unrecorded/unrecoverable from notes. Fresh deployer g1ekxkp9zgh059dgdn6knzwr9pvscndahygtna75 needs faucet; deploy immediately after via local RPC relay (gnokey -remote tcp://127.0.0.1:8791). Do not claim live deployment link until addpkg tx confirms and render verifies.

## DEPLOYED 15 Dec 2026 — Onyx testnet LIVE

- Live realm: https://onyx.testnets.gno.land/r/g1ekxkp9zgh059dgdn6knzwr9pvscndahygtna75/hearthside
- Package: `gno.land/r/g1ekxkp9zgh059dgdn6knzwr9pvscndahygtna75/hearthside`
- addpkg tx: `432Zgebv5qGSoXeBOOTN5UU8xdNx7Q0h2DcLtzjq06U=` at height 1877906, gas used 74151735. GPAS enabled package seconds later (initial call/render 404 until activation, then render 200).
- SetKeeper tx: `NmLR5mVvrOSuIuVA1euOFvgQ/HFgNGusN87dzXldhWQ=` at height 1877920, KeeperSet event keeper=g1ekxkp9zgh059dgdn6knzwr9pvscndahygtna75.
- Render verified 200: "Hearthside — the on-chain tavern", rounds 0, guestbook 0, tips 0, keeper shown.
- Demo video: https://youtu.be/SUzz5WGjC30
- Mainnet deploy still required by Fri 18 Dec 02:00 Lagos per 11 Dec rule; BUIDL must be submitted before Wed 16 Dec 02:00 Lagos for GNOT batch screening.
