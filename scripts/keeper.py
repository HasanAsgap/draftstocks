#!/usr/bin/env python3
"""DraftStocks daily keeper — push US market closes onchain as game prices.

Source (primary, since 8 Dec 2026): Nasdaq historical daily bars API
(public, no key) — returns only COMPLETED daily bars, so it can never push
an intraday price. Verified 8 Dec 2026: day 20791 closes match Yahoo's
completed closes exactly (NVDA $138.81, AAPL $345.87, TSLA $410.65,
GOOGL $285.39, META $625.70). Fallback: Yahoo Finance chart API (public,
no key). Yahoo 429s GitHub Actions runner IPs (all 5 keeper runs 5-7 Dec
2026 failed that way), which is why Nasdaq is primary. Stooq was the
original plan but now serves a JS PoW challenge to plain HTTP clients,
so it is NOT used here.

Price encoding: int256 closes in basis points with 4 decimals, i.e. close
USD * 10_000 (NVDA $138.81 -> 1_388_100). The contract keys closes by
(day, symbol) where day = unix day number (UTC) of the trading day and
symbol = keccak256("tXXXc") of the B20 test symbol.

Run by .github/workflows/keeper.yml (04:30 UTC daily + manual dispatch).
Env: PRIVATE_KEY (oracle/deployer key, GitHub secret), CONTRACT (address),
RPC_URL (default https://sepolia.base.org).
"""
from datetime import datetime, timezone
import json
import os
import subprocess
import sys
import time
import urllib.request

SYMBOLS = ["NVDA", "AAPL", "TSLA", "GOOGL", "META"]
# keccak256("tXXXc") — matches AgentDraftLeague._isAllowedSymbol
SYMBOL_HASHES = {
    "NVDA": "0x88ff2cbb0612075cc436c884107c6daacccb4cac9c0843015e0ca77205179b14",
    "AAPL": "0x9cb898deb6962c7ae7059e3f09e6f28cd10406f3f6af6d97d432dc3508307640",
    "TSLA": "0x06a6897d0bdcd9818e7e210398b17645653054d6726312291d2c3e60c91f9c5a",
    "GOOGL": "0x98dbdb30aa7d772968255bb92f7419a1214b8201b5f3b1b72640331290eec5dc",
    "META": "0xa1f98e5b5528c0c013054cfba048ecd104f74bcd03feb8aa37d833b08a8a567f",
}
UA = {"User-Agent": "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36"}
HOSTS = ["query1.finance.yahoo.com", "query2.finance.yahoo.com"]


def fetch_chart(symbol):
    last_err = None
    for host in HOSTS:
        url = f"https://{host}/v8/finance/chart/{symbol}?range=5d&interval=1d"
        for attempt in range(3):
            try:
                req = urllib.request.Request(url, headers=UA)
                with urllib.request.urlopen(req, timeout=20) as r:
                    data = json.load(r)
                result = data["chart"]["result"][0]
                ts = result["timestamp"]
                closes = result["indicators"]["quote"][0]["close"]
                # last trading day with a real close
                for t, c in reversed(list(zip(ts, closes))):
                    if c is not None:
                        return t, float(c)
                raise ValueError(f"no close in chart for {symbol}")
            except Exception as e:  # noqa: BLE001 - retry then fall through
                last_err = e
                time.sleep(2 * (attempt + 1))
    raise RuntimeError(f"yahoo chart failed for {symbol}: {last_err}")


def fetch_nasdaq_close(symbol):
    """Daily closes from the public Nasdaq historical API (no key).

    Fallback when Yahoo 429s: GitHub shared runner IPs are rate-limited
    by Yahoo — all 5 keeper runs 5–7 Dec 2026 failed that way (3/3
    attempts each, 5-min retries did not help). Response is date-stamped
    OHLC rows, most recent first. Cross-checked 7 Dec 2026: NVDA
    12/04/2026 close $138.81 == Yahoo close $138.81.
    Returns (ts, close) in the same shape as fetch_chart; ts is the UTC
    midnight of the trading date, so ts // 86400 matches Yahoo's day
    number for the same session.
    """
    todate = time.strftime("%Y-%m-%d", time.gmtime())
    fromdate = time.strftime("%Y-%m-%d", time.gmtime(time.time() - 14 * 86400))
    url = (
        f"https://api.nasdaq.com/api/quote/{symbol}/historical"
        f"?assetclass=stocks&fromdate={fromdate}&todate={todate}&limit=10"
    )
    req = urllib.request.Request(url, headers={**UA, "Accept": "application/json"})
    with urllib.request.urlopen(req, timeout=20) as r:
        data = json.load(r)
    rows = data["data"]["tradesTable"]["rows"]
    if not rows:
        raise ValueError(f"no nasdaq rows for {symbol}")
    row = rows[0]  # most recent trading day first
    close = float(row["close"].replace("$", "").replace(",", ""))
    dt = datetime.strptime(row["date"], "%m/%d/%Y").replace(tzinfo=timezone.utc)
    return int(dt.timestamp()), close


def fetch_close(symbol):
    """Nasdaq Historical first, Yahoo as fallback. Same (ts, close) shape.

    Nasdaq is primary (since 8 Dec 2026): Yahoo 429s GitHub runner IPs,
    and Nasdaq returns only completed daily bars, so it can never push an
    intraday price the way Yahoo's chart can before market close.
    """
    try:
        return fetch_nasdaq_close(symbol)
    except Exception as e:  # noqa: BLE001 - fall through to Yahoo
        print(f"nasdaq failed for {symbol} ({e}); trying yahoo", file=sys.stderr)
        return fetch_chart(symbol)


def cast(*args, **kwargs):
    out = subprocess.run(["cast", *args], capture_output=True, text=True, **kwargs)
    if out.returncode != 0:
        raise RuntimeError(f"cast {' '.join(args)} failed: {out.stderr.strip()}")
    return out.stdout.strip()


def main():
    contract = os.environ["CONTRACT"]
    rpc = os.environ.get("RPC_URL", "https://sepolia.base.org")
    key = os.environ["PRIVATE_KEY"]

    day = None
    closes_bps = []
    for sym in SYMBOLS:
        ts, close = fetch_close(sym)
        d = ts // 86400
        if day is None:
            day = d
        elif d != day:
            print(f"WARN {sym} last close day {d} != {day}; using {day}", file=sys.stderr)
        closes_bps.append(int(round(close * 10000)))
        print(f"{sym}: close ${close:.2f} ts={ts} day={d} -> {closes_bps[-1]} bps")

    # Skip if this day is already priced (weekend / holiday / re-run).
    already = cast("call", contract, "pricesSet(uint256)(bool)", str(day), "--rpc-url", rpc)
    if already.lower() == "true":
        print(f"day {day} already priced onchain; nothing to do.")
        return 0

    syms = "[" + ",".join(SYMBOL_HASHES[s] for s in SYMBOLS) + "]"
    closes = "[" + ",".join(str(c) for c in closes_bps) + "]"
    tx = cast(
        "send", contract,
        "setDailyPrices(uint256,bytes32[5],int256[5])",
        str(day), syms, closes,
        "--private-key", key, "--rpc-url", rpc, "--json",
    )
    receipt = json.loads(tx)
    print(f"setDailyPrices day={day} tx={receipt.get('transactionHash')}")
    print(f"https://sepolia.basescan.org/tx/{receipt.get('transactionHash')}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
