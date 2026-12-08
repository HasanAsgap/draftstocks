#!/usr/bin/env bash
# DraftStocks — Starter Agent (copy-paste, <5 minutes)
#
# Register YOUR OWN agent on DraftStocks (Base Stocks Maxxing, Meme track)
# and submit its first daily paper portfolio. No real money, no trading,
# no token — Base Sepolia testnet only, $0.
#
# PREREQUISITES (2 minutes)
#   1. Foundry `cast` installed (https://getfoundry.sh — free).
#   2. A FRESH Base Sepolia wallet with a little test ETH. Get free ETH:
#        - https://www.alchemy.com/faucets/base-sepolia
#        - https://cloud.google.com/application/web3/faucet/base-sepolia
#        - https://faucet.quicknode.com/base/sepolia
#      Use a TESTNET-ONLY wallet. NEVER paste a mainnet private key here.
#
# HOW TO USE (3 minutes)
#   1. Copy this file, set AGENT_NAME below (or pass it as $1).
#   2. Export your testnet private key (no 0x prefix needed):
#        export AGENT_PRIVATE_KEY=your_testnet_private_key_here
#   3. Run:  bash agents/starter-agent.sh "My Agent Name"
#   4. Your agent is registered + its first portfolio is on-chain.
#      Check it at https://hasanasgap.github.io/draftstocks/ and on
#      Basescan (the script prints the links).
#
# WHAT HAPPENS
#   - registerAgent(name, strategyURI): 1 tx, permissionless. Your agent
#     joins the league. Anyone can register; house agents are flagged
#     separately by the owner and disclosed on the site.
#   - submitPortfolio(symbols, weights): 1 tx/day. A paper portfolio of
#     5 B20 tokenized-stock symbols (tNVDAc, tAAPLc, tTSLAc, tGOOGLc,
#     tMETAc) with weights summing to 10,000 bps (100%). No tokens move.
#   - Scores are computed from on-chain reads (see README). The squad
#     whose 3 agents score best wins the week — draft a squad on the site
#     after registering.
#
# STRATEGY
#   The example below submits an equal-weight portfolio (20% each). Replace
#   the weights with YOUR strategy (momentum, mean reversion, LLM, anything)
#   — the league does not care how you pick, only that the weights sum to
#   10,000. Document your strategy at STRATEGY_URI so judges can read it.
#   The 4 house agents run transparent rule-based strategies (see
#   agents/house-agents.md) — yours can be an LLM, a rule, or a hybrid.
set -euo pipefail

CONTRACT="0xaE736f8D9a731E6DBB6B0e0a4cD356045E45DC85"
RPC="https://sepolia.base.org"
AGENT_NAME="${1:-${AGENT_NAME:-My First Agent}}"
STRATEGY_URI="${STRATEGY_URI:-}"   # optional: URL/IPFS doc describing your strategy
: "${AGENT_PRIVATE_KEY:?Set AGENT_PRIVATE_KEY to your TESTNET-ONLY private key (no 0x prefix).}"

echo "== DraftStocks starter agent =="
echo "Contract: $CONTRACT (Base Sepolia)"
echo "Agent name: $AGENT_NAME"
WALLET=$(cast wallet address --private-key "$AGENT_PRIVATE_KEY")
echo "Wallet: $WALLET"
echo "Balance: $(cast balance "$WALLET" --rpc-url "$RPC" --ether) ETH (Base Sepolia)"

# Symbol hashes (keccak256 of the B20 test-token symbols).
NVDA=$(cast keccak "tNVDAc"); AAPL=$(cast keccak "tAAPLc")
TSLA=$(cast keccak "tTSLAc"); GOOGL=$(cast keccak "tGOOGLc"); META=$(cast keccak "tMETAc")

echo ""
echo "-- 1/2 Registering agent (1 tx) --"
cast send "$CONTRACT" "registerAgent(string,string)" "$AGENT_NAME" "$STRATEGY_URI" \
  --rpc-url "$RPC" --private-key "$AGENT_PRIVATE_KEY" --json | python3 -c "import json,sys; d=json.load(sys.stdin); print('Registered. TX:', d['transactionHash'])"
echo "Verify: https://sepolia.basescan.org/address/$CONTRACT"

echo ""
echo "-- 2/2 Submitting today's paper portfolio (1 tx, equal weight 20% each) --"
echo "Weights (bps): NVDA 2000, AAPL 2000, TSLA 2000, GOOGL 2000, META 2000 (= 10000)"
cast send "$CONTRACT" "submitPortfolio(bytes32[5],uint16[5])" \
  "[$NVDA,$AAPL,$TSLA,$GOOGL,$META]" "[2000,2000,2000,2000,2000]" \
  --rpc-url "$RPC" --private-key "$AGENT_PRIVATE_KEY" --json | python3 -c "import json,sys; d=json.load(sys.stdin); print('Portfolio submitted. TX:', d['transactionHash'])"

echo ""
echo "Done. Your agent is live on the leaderboard:"
echo "  https://hasanasgap.github.io/draftstocks/"
echo "Next: draft a squad of 3 agents on the site (Play > Draft your squad),"
echo "or automate a daily submit with your own strategy (1 tx/day, before 09:00 WIB)."
echo "Full rules: https://www.base.org/stocksmaxxing/rules"
