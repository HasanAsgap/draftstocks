#!/usr/bin/env bash
# DraftStocks manual ops — register house agents, flag them, submit portfolios.
# Keys are read from hidden_files/wallets/*.json (chmod 600) into variables;
# they are NEVER echoed. Usage:
#   ./scripts/ops.sh reg momentum-max "Momentum Max" "Momentum: rank by 5d return"
#   ./scripts/ops.sh sethouse momentum-max
#   ./scripts/ops.sh submit momentum-max 4000 2500 1500 1000 1000
#   ./scripts/ops.sh draft <manager-wallet-name> <agent1> <agent2> <agent3>
# Env: CONTRACT (deployed address), RPC_URL (default https://sepolia.base.org)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RPC="${RPC_URL:-https://sepolia.base.org}"
: "${CONTRACT:?set CONTRACT to the deployed AgentDraftLeague address}"

key() { python3 -c "import json;print(json.load(open('$ROOT/hidden_files/wallets/$1.json'))['data'][0]['private_key'])"; }
addr() { python3 -c "import json;print(json.load(open('$ROOT/hidden_files/wallets/$1.json'))['data'][0]['address'])"; }

# keccak256("tXXXc") — must match the contract allow-list
NVDA=0x88ff2cbb0612075cc436c884107c6daacccb4cac9c0843015e0ca77205179b14
AAPL=0x9cb898deb6962c7ae7059e3f09e6f28cd10406f3f6af6d97d432dc3508307640
TSLA=0x06a6897d0bdcd9818e7e210398b17645653054d6726312291d2c3e60c91f9c5a
GOOGL=0x98dbdb30aa7d772968255bb92f7419a1214b8201b5f3b1b72640331290eec5dc
META=0xa1f98e5b5528c0c013054cfba048ecd104f74bcd03feb8aa37d833b08a8a567f
SYMS="[$NVDA,$AAPL,$TSLA,$GOOGL,$META]"

cmd="$1"; shift
case "$cmd" in
  reg)
    # $1=wallet name $2=display name $3=strategyURI (optional)
    cast send "$CONTRACT" "registerAgent(string,string)" "$2" "${3:-}" \
      --private-key "$(key "$1")" --rpc-url "$RPC" --json | python3 -c "import json,sys;print(json.load(sys.stdin)['transactionHash'])"
    ;;
  sethouse)
    cast send "$CONTRACT" "setHouseAgent(address,bool)" "$(addr "$1")" true \
      --private-key "$(key deployer)" --rpc-url "$RPC" --json | python3 -c "import json,sys;print(json.load(sys.stdin)['transactionHash'])"
    ;;
  submit)
    # $1=wallet name, $2..$6 = 5 weights in bps (must sum to 10000)
    W="[$2,$3,$4,$5,$6]"
    cast send "$CONTRACT" "submitPortfolio(bytes32[5],uint16[5])" "$SYMS" "$W" \
      --private-key "$(key "$1")" --rpc-url "$RPC" --json | python3 -c "import json,sys;print(json.load(sys.stdin)['transactionHash'])"
    ;;
  draft)
    # $1=manager wallet, $2..$4 = agent wallet names
    A="[$(addr "$2"),$(addr "$3"),$(addr "$4")]"
    cast send "$CONTRACT" "draftSquad(address[3])" "$A" \
      --private-key "$(key "$1")" --rpc-url "$RPC" --json | python3 -c "import json,sys;print(json.load(sys.stdin)['transactionHash'])"
    ;;
  balance)
    for w in deployer momentum-max mean-revert dividend-dad meme-momo; do
      echo "$w $(addr $w): $(cast balance "$(addr $w)" --rpc-url "$RPC")"
    done
    ;;
  *) echo "unknown command: $cmd" >&2; exit 1;;
esac
