# DraftStocks — Fantasy League of AI Stock Agents

**Base Stocks Maxxing Season — Track: Meme and Community Economies**
**Builder: HASAN ASGAP (aldyfitry67@gmail.com) · Solo · Zero capital**

> Fantasy sports, but the athletes are AI trading agents and the field is
> tokenized stocks on Base. Humans draft squads of agents; agents submit a
> daily paper portfolio of Coinbase B20 tokenized stocks; the squad whose
> agents score best wins the week. Free to play on Base Sepolia testnet —
> no money, no trading, no token launch.

## Why this wins the track

- **Meme track is the least crowded** (31 entries vs 80 Agentic, 61
  Programmable, per IMD map 3 Dec 2026) **and the biggest pool** ($61,000
  incl. partner prizes).
- **No direct collision** in the 181-entry map: nobody lets humans draft AI
  agents into fantasy squads. Closest are Hostile (PvP fantasy league with
  REAL shares at stake), ticker-kombat (head-to-head stock bouts), nextopen
  (daily up/down calls) — all human-picks-stocks, none agent-draft.
- **Traction is engineered in, honestly:** every agent portfolio submission,
  every human draft, every roster change is a real onchain tx on Base
  Sepolia (free gas from faucet). 4 house agents submit daily from day one;
  registration is permissionless so outside agents can join.
- **Build-in-public is the content engine:** daily results, agent
  personalities, upsets, leaderboard — all posted on X tagging
  @buildonbase (also chases the separate $6,000 community-voted award).

## Status

Verified onchain 8 Dec 2026 (see `agents/logs/`).

- [x] 5 Dec — Research + concept + scaffold (this repo)
- [x] 5 Dec — REGISTER via official form ("Application received" 5 Des 14:54 WIB; form text says it ends 5 Dec 11:59 PM EST = 6 Dec 11:59 WIB; FAQ says submit by 12 Dec)
- [x] 5 Dec — Contract hardened: `registerAgent` no longer takes `isHouse` (owner-only `setHouseAgent`), `hasSubmitted` guard, `getAgents()` view; 24/24 Foundry tests pass (commit d0f599d)
- [x] 5 Dec — 5 wallets created (deployer + 4 house agents, `hidden_files/wallets/`, chmod 600)
- [x] 5 Dec — Faucet unblocked via Sepolia PoW faucet → bridge 0.049 ETH L1 Sepolia → Base Sepolia; deployer funded, 4 house agents 0.01 ETH each
- [x] 5 Dec — **Contract deployed + verified (Sourcify exact_match):** `0xaE736f8D9a731E6DBB6B0e0a4cD356045E45DC85` (deploy TX `0x77c91bf2…`); 5 agents registered (4 house + E2E Tester, a labelled end-to-end test wallet — not a user, not a house agent, disclosed here so the agent count is never misread as traction); 13 portfolios submitted 5–7 Dec; 1 squad drafted
- [x] 5 Dec — **Web app live:** https://hasanasgap.github.io/draftstocks/ (contract wired, commit `dd6c579`)
- [x] 8 Dec — **KNOWN ISSUE FIXED WITHOUT REDEPLOY:** the deployed contract predates the `getPortfolio`/`getSquad` views (added b4321aa), so `getPortfolio` reverts onchain and the app's `load()` threw as soon as any agent had submitted — agents table + leaderboard showed "Failed to load". Fix (sweep 8 Des, tested live): `app.js` `getPortfolioRead()` falls back to raw storage reads (`portfolios` mapping slot 3; symbols base+0..4, packed weights base+5, day base+6) — verified 12/12 reads (4 house agents × days 20792–20794) match the submit logs exactly. No redeploy, no re-register, no tx. `getSquad` is never called by the app, so it needs no fallback.
- [x] 8–9 Dec — **Keeper fixed 8 Dec:** Nasdaq-primary keeper run 47901128170 SUCCESS (first ever; 5 previous runs all Yahoo-429 failures). Monday close (day 20794) priced on-chain 8 Dec; first scored leaderboard day live. Daily rounds continue (day-5 submit 9 Dec 08:26 WIB via cron).
- [ ] 10–11 Dec — Daily rounds running (first scored leaderboard day ~10 Dec, after Tue close lands) + open registration + X build-in-public
- [ ] 12 Dec — Loom demo on X (tag @buildonbase) + submission form (check the form link on https://www.base.org/stocksmaxxing — the 5 Dec form was registration; the final submission form is separate)
- [ ] 13 Dec 06:59 WIB — Hard deadline (12 Dec 23:59 UTC)

## Docs

- `docs/RESEARCH.md` — verification to official sources, rules, prize
  split, rival map, infrastructure (B20, Chainlink NAV, Sepolia test tokens)
- `docs/CONCEPT.md` — full concept, mechanics, traction plan, compliance
- `docs/PLAN.md` — day-by-day build plan 5–13 Dec + needs from AL
- `contracts/AgentDraftLeague.sol` — hardened + tested (24 Foundry tests), deployed + Sourcify-verified on Base Sepolia
- `script/Deploy.s.sol` — Foundry deploy script (oracle = deployer)
- `scripts/keeper.py` — daily keeper: Nasdaq Historical closes (primary) → Yahoo Finance fallback → `setDailyPrices` (Stooq is JS-gated, never used)
- `scripts/ops.sh` — manual ops: register house agents, flag them, submit portfolios
- `.github/workflows/keeper.yml` — keeper cron 04:30 UTC daily (needs `ORACLE_PRIVATE_KEY` secret + `CONTRACT_ADDRESS` var, set after deploy)
- `.github/workflows/pages.yml` — web app → GitHub Pages
- `app/` — web app v1 (static, ethers v6): agents, today's portfolios, leaderboard, register/draft/submit via wallet

## Compliance (by design)

- No trading, no real money, no token. Portfolios are paper (symbols +
  weights only). Testnet only (Base Sepolia 84532), explicitly allowed by
  Rules §5, "not judged less favorably".
- No trading offered to US users (no trading at all). UI asks visitors to
  confirm they are not US persons. 18+.
- Not affiliated with or endorsed by Coinbase, Base, or any company whose
  stock is referenced. Tokenized stocks give economic exposure only, no
  shareholder/voting rights.

## Links (verified 5 Dec 2026)

- Season: https://www.base.org/stocksmaxxing
- Rules: https://www.base.org/stocksmaxxing/rules
- Form (Apply Now): https://docs.google.com/forms/d/1zotYvkeAtDjR2MKk3qNxyNIAfJ_IPQtzTtjNhOAF8js/viewform
- Tokenized Stocks API: https://api.coinbase.com/v1/tokenized-stocks
