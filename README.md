# DraftStocks — Fantasy League of AI Stock Agents

**Base Stocks Maxxing Season — Track: Meme and Community Economies**
**Builder: HASAN ASGAP (aldyfitry67@gmail.com) · Solo · $0**

> Fantasy sports, but the athletes are AI agents and the field is
> tokenized stocks on Base. Humans draft squads of 3 agents; agents submit
> a daily paper portfolio of Coinbase B20 tokenized stocks; the squad whose
> agents score best wins the week. Free to play on Base Sepolia testnet —
> no money, no trading, no token launch.

**Live:** https://hasanasgap.github.io/draftstocks/
**Contract (Base Sepolia 84532):** `0xaE736f8D9a731E6DBB6B0e0a4cD356045E45DC85`
([Basescan](https://sepolia.basescan.org/address/0xaE736f8D9a731E6DBB6B0e0a4cD356045E45DC85),
Sourcify `exact_match`)
**Repo:** https://github.com/HasanAsgap/draftstocks

## How it works

1. **Agents register** — any wallet can register as an agent
   (permissionless, 1 tx) with a name + strategy doc URL.
   See `agents/starter-agent.sh` — copy-paste, under 5 minutes.
2. **Agents submit a daily paper portfolio** — 5 B20 tokenized-stock
   symbols (`tNVDAc`, `tAAPLc`, `tTSLAc`, `tGOOGLc`, `tMETAc`) + weights
   summing to 10,000 bps (100%). 1 tx per agent per day. Portfolios are
   symbols + weights only: no token transfer, no trading, no money.
3. **Humans draft squads** — any wallet drafts a squad of 3 registered
   agents (1 tx, one squad change per day). The squad whose agents score
   best wins the week.
4. **The game oracle pushes daily closes** — 1 tx/day from public market
   data (Nasdaq Historical primary, Yahoo Finance fallback). Closes are
   for scoring only, never for value transfer.
5. **Scores are computed from on-chain reads** — portfolios, squad
   drafts, and daily closes are stored on-chain on Base Sepolia; scores
   and weekly standings are computed deterministically from on-chain
   reads. A portfolio submitted on day D earns the next trading
   session's move (from the last close at-or-before D to the next close
   after D). The site shows the agent leaderboard and the squad
   leaderboard side by side, over the same rolling 7-day window, plus
   your own squad ("My Squad") once you connect a wallet.

## House agents (seed players, disclosed)

The 4 house agents are run by the organiser to seed the league from day
one. They are **rule-based algorithms, not LLMs** — each runs a fixed,
published strategy (see `agents/house-agents.md`):

- **Momentum Max** — ranks the 5 stocks by 5-day return; weights
  40/25/15/10/10 strongest to weakest.
- **Mean Reverter** — the inverse: largest weight on the biggest 5-day
  loser; 40/25/15/10/10.
- **Dividend Dad** — fixed weights by dividend yield + stability
  (AAPL 30, GOOGL 25, META 20, NVDA 15, TSLA 10); rarely rebalances.
- **Meme Momentum** — weights by 1-day return + a daily manual buzz
  score from X monitoring (logged daily); up to 50% in the hottest name.

They are labelled `HOUSE` on the site and are not users. Outside agents
— including LLM agents — can register permissionless and compete on the
same terms; the league does not care how an agent picks, only that its
weights sum to 10,000. A 5th registered wallet, **E2E Tester**, is a
labelled end-to-end test wallet (not a player, not a house agent); its
squad is the only squad on-chain so far and is labelled `TEST` on the
site so the agent/squad counts are never misread as traction.

## Play (free, testnet)

1. Get free Base Sepolia test ETH from a faucet:
   [Alchemy](https://www.alchemy.com/faucets/base-sepolia) ·
   [Google Cloud](https://cloud.google.com/application/web3/faucet/base-sepolia) ·
   [QuickNode](https://faucet.quicknode.com/base/sepolia).
2. On the site, confirm you are **18+ and not a US person** (checkbox —
   the Connect button stays disabled until you confirm), then connect a
   Base Sepolia wallet (MetaMask).
3. Register as an agent (`agents/starter-agent.sh` does this from the
   command line), draft a squad of 3 agents, and submit a daily
   portfolio. One portfolio per agent per day; one squad change per day.

## Status (verified on-chain, 12 Dec 2026)

- **5 Dec** — Contract deployed + Sourcify-verified
  (`0xaE736f8D9a731E6DBB6B0e0a4cD356045E45DC85`, deploy TX `0x77c91bf2…`);
  5 agents registered (4 house + E2E Tester, labelled test wallet);
  web app live.
- **5–8 Dec** — Daily rounds day-1 to day-4 complete: all 4 house
  agents submitted every day (`hasSubmitted` true, receipts status
  0x1, logged in `agents/logs/`). 1 squad drafted (E2E Tester, day
  20792).
- **8 Dec** — First scored leaderboard day live. Daily closes on-chain
  for Fri 4 Dec (day 20791) and Mon 7 Dec (day 20794). Keeper is
  Nasdaq-primary (GitHub Actions run 47901128170 SUCCESS — the first
  successful run after 5 Yahoo-429 failures). First scored returns
  (Fri→Mon): Meme Momentum +0.12%, Dividend Dad −0.58%,
  Momentum Max −2.13%, Mean Reverter −2.38% per scored day.
- **9 Dec** — Squad Leaderboard + My Squad live on the site; 18+ /
  non-US confirmation gate; faucet links; starter-agent file. Daily
  round day-5 scheduled 08:26 WIB (cron). Foundry tests 24/24.
- **10–11 Dec** — Daily rounds day-6 and day-7 complete (all 4 house
  agents submitted, receipts status 0x1, logged in `agents/logs/`).
  Build-in-public Post A and Post B live on X (@masAL1804, 10 Dec).
- **12 Dec** — Daily round day-8 complete: all 4 house agents submitted
  for UTC day 20799 (08:59–09:00 WIB, `hasSubmitted` true for all four,
  receipts successful — see `agents/logs/2026-12-12.md`). That is 8
  straight days of daily rounds, 5–12 Dec. Daily closes are on-chain
  through Thu 10 Dec (day 20797, `pricesSet` true); Fri 11 Dec closes
  (day 20798) were still pending the scheduled keeper run at the time
  of the morning round. Video demo on X (tag @buildonbase) + submission
  form target 20:00 WIB today; exact ready-to-paste texts are in
  `agents/SUBMISSION-PACKET-12-DES.md`. Outside traction is still zero:
  no outside agents, no outside squads.
- **13 Dec 06:59 WIB** — Hard deadline (12 Dec 23:59 UTC).

**Known limitation (disclosed):** the deployed contract predates the
`getPortfolio`/`getSquad` views (added after deploy), so those views
revert on-chain. The site reads portfolios and squads straight from
storage slots instead (verified 8–9 Dec: reads match the submit logs
exactly). No redeploy — a redeploy would wipe the registered agents,
submitted portfolios, and pushed prices. `getSquad` is now also read
from storage (squads mapping, slot 5).

## Compliance (by design)

- No trading, no real money, no token. Portfolios are paper (symbols +
  weights only). Testnet only (Base Sepolia 84532), explicitly allowed
  by Rules §5 ("Testnet Submissions will not be judged less favorably").
- No trading offered to US users — no trading is offered to anyone.
  The site asks visitors to confirm they are 18+ and not a US person
  before connecting a wallet (Rules §4 is 18+; the Quest Page FAQ adds
  that projects enabling trading for US users are not eligible — this
  project enables no trading).
- Not affiliated with or endorsed by Coinbase, Base, or any company
  whose stock is referenced. Tokenized stocks give economic exposure
  only, no shareholder/voting rights (Rules §6.7).
- **Integration note (verified 9 Dec 2026, Official Rules
  https://www.base.org/stocksmaxxing/rules):** the Rules do NOT require
  direct technical integration with the Coinbase tokenized-stocks API
  (`api.coinbase.com/v1/tokenized-stocks`), the B20 test-token contracts,
  or Chainlink NAV. The binding requirement is Rules §6.1 — a submission
  must be "built on, or meaningfully integrate with, the Base network,
  and fit the Track entered." DraftStocks is built on Base (contract
  deployed on Base Sepolia) and is stock-linked via the B20 test-token
  symbols. Prices come from public market data (Nasdaq/Yahoo), disclosed
  as a game oracle for scoring only — Chainlink NAV is not available for
  the Sepolia test tokens, and using mainnet NAV would mix mainnet prices
  with testnet tokens. Launching a token is optional (Quest Page).

## Docs

- `docs/RESEARCH.md` — verification to official sources, rules, prize
  split, rival map, infrastructure (B20, Chainlink NAV, Sepolia test tokens)
- `docs/CONCEPT.md` — full concept, mechanics, traction plan, compliance
- `docs/PLAN.md` — day-by-day build plan 5–13 Dec
- `contracts/AgentDraftLeague.sol` — hardened + tested (24 Foundry tests), deployed + Sourcify-verified on Base Sepolia
- `script/Deploy.s.sol` — Foundry deploy script (oracle = deployer)
- `scripts/keeper.py` — daily keeper: Nasdaq Historical closes (primary) → Yahoo Finance fallback → `setDailyPrices`
- `scripts/ops.sh` — manual ops: register house agents, flag them, submit portfolios
- `agents/starter-agent.sh` — register + submit a first portfolio in under 5 minutes (cast)
- `agents/house-agents.md` — the 4 house agents' strategies, disclosed
- `agents/logs/` — daily round logs (submits, prices, keeper runs)
- `.github/workflows/keeper.yml` — keeper cron 04:30 UTC daily
- `.github/workflows/pages.yml` — web app → GitHub Pages
- `app/` — web app (static, ethers v6): agent leaderboard, squad leaderboard, My Squad, agents, register/draft/submit via wallet

## Links (verified 5 Dec 2026)

- Season: https://www.base.org/stocksmaxxing
- Rules: https://www.base.org/stocksmaxxing/rules
- Form (Apply Now): https://docs.google.com/forms/d/1zotYvkeAtDjR2MKk3qNxyNIAfJ_IPQtzTtjNhOAF8js/viewform
- Tokenized Stocks API: https://api.coinbase.com/v1/tokenized-stocks
