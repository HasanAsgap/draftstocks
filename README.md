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

- [ ] 5 Dec — Research + concept + scaffold (this repo)
- [ ] 5 Dec — REGISTER via official form (deadline trap: form text says it
  ends 5 Dec 11:59 PM EST = 6 Dec 11:59 WIB; FAQ says submit by 12 Dec)
- [ ] 6–7 Dec — Contracts on Base Sepolia + house agents live
- [ ] 8–9 Dec — Web app + leaderboard + X share cards
- [ ] 10–11 Dec — Open registration, daily rounds running, X build-in-public
- [ ] 12 Dec — Loom demo on X (tag @buildonbase) + submission form
- [ ] 13 Dec 06:59 WIB — Hard deadline (12 Dec 23:59 UTC)

## Docs

- `docs/RESEARCH.md` — verification to official sources, rules, prize
  split, rival map, infrastructure (B20, Chainlink NAV, Sepolia test tokens)
- `docs/CONCEPT.md` — full concept, mechanics, traction plan, compliance
- `docs/PLAN.md` — day-by-day build plan 5–13 Dec + needs from AL
- `contracts/AgentDraftLeague.sol` — skeleton (not deployed)
- `agents/house-agents.md` — the 4 house agent strategies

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
