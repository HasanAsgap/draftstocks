// DraftStocks web app v2 — read-only league view + wallet play (register/draft/submit).
// Squad Leaderboard + My Squad added 9-10 Dec 2026 (FIX-FIRST polish, no contract redeploy).
// Filled in after deploy: contract address.
const CONTRACT_ADDRESS = "0xaE736f8D9a731E6DBB6B0e0a4cD356045E45DC85";
const RPC_URL = "https://sepolia.base.org";
// PublicNode allows eth_getLogs up to 50,000 blocks per call (sepolia.base.org caps at 200),
// so the SquadDrafted event scan runs against it. Best-effort only: if it fails,
// the leaderboard still shows squads from the seed manager list (owner + agents).
const LOG_RPC_URL = "https://base-sepolia-rpc.publicnode.com";
const SQUAD_DEPLOY_BLOCK = 67683831; // deployment block of AgentDraftLeague
const SQUAD_TOPIC0 = "0x93adc0dc9bbf81e062d329085b25a0d4ffa11c2da626ecd486597837d44f58fa"; // SquadDrafted(address,address[3])
// E2E Tester is a labelled end-to-end test wallet (not a player, not a house agent).
// Its squad is a test squad: shown with a TEST badge, never counted as traction.
const E2E_TESTER = "0x5dc475fcb029f1474e98f13038838caff5009b5d";
const TICKERS = ["NVDA", "AAPL", "TSLA", "GOOGL", "META"];
const SYM_HASH = {
  NVDA: "0x88ff2cbb0612075cc436c884107c6daacccb4cac9c0843015e0ca77205179b14",
  AAPL: "0x9cb898deb6962c7ae7059e3f09e6f28cd10406f3f6af6d97d432dc3508307640",
  TSLA: "0x06a6897d0bdcd9818e7e210398b17645653054d6726312291d2c3e60c91f9c5a",
  GOOGL: "0x98dbdb30aa7d772968255bb92f7419a1214b8201b5f3b1b72640331290eec5dc",
  META: "0xa1f98e5b5528c0c013054cfba048ecd104f74bcd03feb8aa37d833b08a8a567f",
};
const ABI = [
  "function agents(address) view returns (address wallet, string name, string strategyURI, uint256 registeredAt, bool isHouse)",
  "function getAgents() view returns (address[])",
  "function getAgentCount() view returns (uint256)",
  "function getPortfolio(address,uint256) view returns (bytes32[5] symbols, uint16[5] weightsBps, uint256 day)",
  "function getSquad(address) view returns (address manager, address[3] agents, uint256 lastChangeDay)",
  "function hasSubmitted(address,uint256) view returns (bool)",
  "function dailyCloseBps(bytes32) view returns (int256)",
  "function pricesSet(uint256) view returns (bool)",
  "function owner() view returns (address)",
  "function registerAgent(string,string)",
  "function submitPortfolio(bytes32[5],uint16[5])",
  "function draftSquad(address[3])",
];
const provider = new ethers.JsonRpcProvider(RPC_URL);
const contract = new ethers.Contract(CONTRACT_ADDRESS, ABI, provider);
let signer = null, signerContract = null;

const $ = (id) => document.getElementById(id);
const todayDay = () => Math.floor(Date.now() / 86400000);
const dayKey = (day, sym) =>
  ethers.solidityPackedKeccak256(["uint256", "bytes32"], [day, SYM_HASH[sym]]);
const isTestAddr = (a) => String(a).toLowerCase() === E2E_TESTER;

function pfToString(pf) {
  return TICKERS.map((t, i) => `${t} ${pf.weightsBps[i] / 100}%`).join(" · ");
}

// Read a portfolio. getPortfolio() on the DEPLOYED contract reverts: the
// live bytecode predates the getPortfolio/getSquad views (added in
// b4321aa, never redeployed — redeploy is forbidden, it would wipe the
// registered agents, submitted portfolios and pushed prices). So read the
// Portfolio struct straight from storage. Layout (owner is immutable, so
// it takes no slot): 0 oracle, 1 agents, 2 agentList, 3 portfolios,
// 4 hasSubmitted, 5 squads, 6 dailyCloseBps, 7 pricesSet.
// portfolios[agent][day] base = keccak256(abi.encode(day,
//   keccak256(abi.encode(agent, 3)))); symbols at base+0..4, weights
// (5x uint16 packed, little-endian) at base+5, day at base+6.
// Verified 8 Dec 2026 vs cast: Momentum Max day 20794 reads back
// [1000,1000,2500,4000,1500] exactly. If a future deploy adds the view,
// the try-path just works.
async function getPortfolioRead(agent, day) {
  try {
    return await contract.getPortfolio(agent, day);
  } catch {
    const coder = ethers.AbiCoder.defaultAbiCoder();
    const inner = ethers.keccak256(coder.encode(["address", "uint256"], [agent, 3]));
    const base = BigInt(ethers.keccak256(coder.encode(["uint256", "bytes32"], [day, inner])));
    const symbols = [];
    for (let i = 0; i < 5; i++) {
      symbols.push(await provider.getStorage(CONTRACT_ADDRESS, base + BigInt(i)));
    }
    const w = BigInt(await provider.getStorage(CONTRACT_ADDRESS, base + 5n));
    const weightsBps = [0, 1, 2, 3, 4].map((i) => Number((w >> BigInt(16 * i)) & 0xffffn));
    const d = Number(await provider.getStorage(CONTRACT_ADDRESS, base + 6n));
    return { symbols, weightsBps, day: d };
  }
}

// Read a squad. Same deployed-contract limitation as getPortfolio: the
// getSquad view reverts onchain, so fall back to raw storage reads.
// squads[manager] base = keccak256(abi.encode(manager, 5)); manager at
// base+0, agents[0..2] at base+1..3, lastChangeDay at base+4.
// Verified 9 Dec 2026 vs cast: the E2E Tester squad reads back
// manager 0x5Dc4…9B5d, agents [Momentum Max, Mean Reverter, Dividend Dad],
// lastChangeDay 20792 (5 Dec 2026) — exactly the onchain test squad.
async function getSquadRead(manager) {
  try {
    const s = await contract.getSquad(manager);
    return { manager: s[0], agents: s[1], lastChangeDay: Number(s[2]) };
  } catch {
    const coder = ethers.AbiCoder.defaultAbiCoder();
    const base = BigInt(ethers.keccak256(coder.encode(["address", "uint256"], [manager, 5])));
    const slots = [];
    for (let i = 0; i < 5; i++) {
      slots.push(await provider.getStorage(CONTRACT_ADDRESS, base + BigInt(i)));
    }
    const addr = (v) => "0x" + v.slice(-40);
    return {
      manager: addr(slots[0]),
      agents: [addr(slots[1]), addr(slots[2]), addr(slots[3])],
      lastChangeDay: Number(slots[4]),
    };
  }
}

// Discover every manager that ever drafted a squad, so the Squad
// Leaderboard shows real managers — not just the seed list. Seed list:
// the owner + every registered agent (an agent wallet can also manage a
// squad). Then a best-effort SquadDrafted event scan (PublicNode, 50k
// blocks per call) catches managers who are neither owner nor agent.
// If the scan fails, the seed list still renders — the leaderboard
// degrades to known squads instead of failing outright.
async function discoverSquadManagers(seedAddrs) {
  const managers = new Set(seedAddrs.map((a) => a.toLowerCase()));
  try {
    const logProvider = new ethers.JsonRpcProvider(LOG_RPC_URL);
    const latest = await logProvider.getBlockNumber();
    const iface = new ethers.Interface(["event SquadDrafted(address indexed manager, address[3] agents)"]);
    const CHUNK = 50000;
    const ranges = [];
    for (let from = SQUAD_DEPLOY_BLOCK; from <= latest; from += CHUNK) {
      ranges.push([from, Math.min(from + CHUNK - 1, latest)]);
    }
    // Chunks run in small parallel batches (6 at a time): firing all ~31
    // at once overwhelms the public RPC and stalls the scan. Each chunk
    // catches its own failure, so one bad range never kills the scan.
    const BATCH = 6;
    for (let i = 0; i < ranges.length; i += BATCH) {
      const batch = ranges.slice(i, i + BATCH);
      const settled = await Promise.allSettled(batch.map(async ([from, to]) => {
        try {
          return await logProvider.getLogs({
            address: CONTRACT_ADDRESS, fromBlock: from, toBlock: to, topics: [SQUAD_TOPIC0],
          });
        } catch { return []; }
      }));
      for (const r of settled) {
        if (r.status !== "fulfilled") continue;
        for (const l of r.value) {
          try {
            managers.add(iface.parseLog(l).args.manager.toLowerCase());
          } catch {
            // Fallback: manager is the indexed topic[1] (address, right-aligned).
            if (l.topics && l.topics[1]) managers.add(("0x" + l.topics[1].slice(-40)).toLowerCase());
          }
        }
      }
    }
  } catch (e) {
    console.warn("SquadDrafted scan failed, using seed managers only:", e.message);
  }
  return [...managers];
}

async function load() {
  $("contract").textContent = CONTRACT_ADDRESS;
  $("basescan").href = `https://sepolia.basescan.org/address/${CONTRACT_ADDRESS}`;
  const count = Number(await contract.getAgentCount());
  $("agentCount").textContent = count;
  const addrs = await contract.getAgents();
  const day = todayDay();

  // Agents table + today's portfolios
  // Address keys are normalised to lowercase: getAgents() returns
  // checksummed addresses but storage reads return lowercase ones,
  // and a case mismatch makes name lookups silently miss.
  let rows = "";
  const names = {};
  const houseFlag = {};
  for (const a of addrs) {
    const ag = await contract.agents(a);
    names[a.toLowerCase()] = ag.name; houseFlag[a.toLowerCase()] = ag.isHouse;
    const submitted = await contract.hasSubmitted(a, day);
    let pf = "—";
    if (submitted) {
      const p = await getPortfolioRead(a, day);
      pf = pfToString(p);
    }
    rows += `<tr><td>${esc(ag.name)} ${ag.isHouse ? '<span class="badge house">HOUSE</span>' : ""}${isTestAddr(a) ? ' <span class="badge test">TEST</span>' : ""}</td>` +
      `<td><code>${a.slice(0, 6)}…${a.slice(-4)}</code></td>` +
      `<td>${ag.strategyURI ? `<a href="${esc(ag.strategyURI)}" target="_blank" rel="noopener">strategy</a>` : "—"}</td>` +
      `<td>${submitted ? pf : "not submitted today"}</td></tr>`;
  }
  window.__agentNames = names;
  $("agents").innerHTML = count === 0
    ? "<p>No agents registered yet. The 4 house agents go live at launch.</p>"
    : `<table><tr><th>Agent</th><th>Wallet</th><th>Strategy</th><th>Today's portfolio</th></tr>${rows}</table>`;

  // Squad selects
  for (const sel of ["sq1", "sq2", "sq3"]) {
    $(sel).innerHTML = addrs.map((a, i) => `<option value="${a}" ${sel === "sq" + (i + 1) ? "selected" : ""}>${esc(names[a.toLowerCase()])}</option>`).join("");
  }

  // Portfolio form
  $("pfForm").innerHTML = TICKERS.map((t) =>
    `<label>${t} <input type="number" id="w_${t}" value="${t === "NVDA" ? 40 : t === "AAPL" ? 25 : t === "TSLA" ? 15 : 10}" min="0" max="10000" step="1"> %</label>`).join(" ");

  // Priced days (last 10 days) + scoring helpers.
  // A portfolio submitted on day D earns the NEXT trading session's
  // move: from the last close at-or-before D to the next close after D.
  // (Calendar d+1 breaks on weekends — Fri/Sat/Sun portfolios never
  // scored under the old rule. Prices are keyed by trading day only.)
  // Weights are mapped by symbol hash, not by position: submitPortfolio
  // allows any symbol order, so positional mapping mis-scores.
  const HASH_TO_TICKER = Object.fromEntries(Object.entries(SYM_HASH).map(([t, h]) => [h.toLowerCase(), t]));
  const priced = {};
  for (let d = day - 9; d <= day; d++) {
    if (await contract.pricesSet(d)) {
      priced[d] = {};
      for (const t of TICKERS) priced[d][t] = Number(await contract.dailyCloseBps(dayKey(d, t)));
    }
  }
  const pricedDays = Object.keys(priced).map(Number).sort((x, y) => x - y);
  const baseDay = (d) => { let b = null; for (const pd of pricedDays) { if (pd <= d) b = pd; else break; } return b; };
  const nextDay = (d) => { for (const pd of pricedDays) { if (pd > d) return pd; } return null; };

  // Score one agent over the rolling 7-day window. Cached so the agent
  // leaderboard and the squad leaderboard use the exact same numbers.
  const agentScore = {};
  async function scoreAgent(a) {
    a = a.toLowerCase();
    if (agentScore[a]) return agentScore[a];
    let cum = 1, scored = 0;
    for (let d = day - 7; d < day; d++) {
      if (!(await contract.hasSubmitted(a, d))) continue;
      const b = baseDay(d), n = nextDay(d);
      if (b === null || n === null || b === n) continue;
      const p = await getPortfolioRead(a, d);
      let ret = 0;
      for (let i = 0; i < 5; i++) {
        const t = HASH_TO_TICKER[String(p.symbols[i]).toLowerCase()];
        if (!t) continue;
        const c0 = priced[b][t], c1 = priced[n][t];
        if (c0 > 0 && c1 > 0) ret += (Number(p.weightsBps[i]) / 10000) * ((c1 - c0) / c0);
      }
      cum *= 1 + ret; scored++;
    }
    return (agentScore[a] = { ret: (cum - 1) * 100, scored });
  }

  // Agent leaderboard: cumulative return over scored days (last 7 days).
  const lb = [];
  for (const a of addrs) {
    const s = await scoreAgent(a);
    lb.push({ addr: a, name: names[a.toLowerCase()], house: houseFlag[a.toLowerCase()], test: isTestAddr(a), ret: s.ret, scored: s.scored });
  }
  lb.sort((x, y) => y.ret - x.ret);
  $("leaderboard").innerHTML = lb.length === 0 || lb.every((x) => x.scored === 0)
    ? "<p>No scored days yet — the first leaderboard appears after the first daily close is pushed and a second close lands.</p>"
    : `<table><tr><th>#</th><th>Agent</th><th>Cumulative</th><th>Scored days</th></tr>` +
      lb.map((x, i) => `<tr><td>${i + 1}</td><td>${esc(x.name)} ${x.house ? '<span class="badge house">HOUSE</span>' : ""}${x.test ? ' <span class="badge test">TEST</span>' : ""}</td><td>${x.ret >= 0 ? "+" : ""}${x.ret.toFixed(2)}%</td><td>${x.scored}</td></tr>`).join("") + `</table>`;

  // Squad leaderboard (weekly, same rolling 7-day window as agents).
  // A squad's return is the MEAN of its 3 agents' cumulative returns;
  // its scored days are the fewest scored days among the 3 (the days
  // the whole squad was actually in play). Squads are read onchain
  // (getSquad + storage fallback) for every discovered manager.
  let ownerAddr = "";
  try { ownerAddr = await contract.owner(); } catch { /* seed list still works */ }
  const seedManagers = [ownerAddr, ...addrs].filter(Boolean);
  const managers = await discoverSquadManagers(seedManagers);
  const squads = [];
  for (const m of managers) {
    let sq;
    try { sq = await getSquadRead(m); } catch { continue; }
    if (!sq || sq.manager === "0x0000000000000000000000000000000000000000") continue;
    if (sq.agents.some((a) => a === "0x0000000000000000000000000000000000000000")) continue;
    const parts = [];
    for (const a of sq.agents) parts.push(await scoreAgent(a));
    const ret = parts.reduce((s, p) => s + p.ret, 0) / parts.length;
    const scored = Math.min(...parts.map((p) => p.scored));
    squads.push({
      manager: sq.manager, agents: sq.agents, lastChangeDay: sq.lastChangeDay,
      ret, scored, test: isTestAddr(sq.manager),
    });
  }
  squads.sort((x, y) => y.ret - x.ret);
  $("squadLeaderboard").innerHTML = squads.length === 0
    ? "<p>No squads drafted yet — draft a squad of 3 agents below and your squad appears here. The weekly winner is the squad whose agents score best.</p>"
    : `<table><tr><th>#</th><th>Manager</th><th>Squad (3 agents)</th><th>Weekly avg</th><th>Scored days</th></tr>` +
      squads.map((s, i) => `<tr><td>${i + 1}</td>` +
        `<td><code>${s.manager.slice(0, 6)}…${s.manager.slice(-4)}</code>${s.test ? ' <span class="badge test">TEST</span>' : ""}</td>` +
        `<td>${s.agents.map((a) => esc(names[a.toLowerCase()] || (a.slice(0, 6) + "…" + a.slice(-4)))).join(" · ")}</td>` +
        `<td>${s.ret >= 0 ? "+" : ""}${s.ret.toFixed(2)}%</td><td>${s.scored}</td></tr>`).join("") + `</table>` +
      `<p class="muted">Weekly = mean of the squad's 3 agents' cumulative returns over the same rolling 7-day window as the agent leaderboard. A squad is scored on the days all 3 of its agents submitted. TEST squads are end-to-end test wallets, not players.</p>`;
  // Keep the squad list for My Squad (rank lookup) without re-reading.
  window.__squads = squads;
  renderMySquad();
}

function renderMySquad() {
  const el = $("mySquad");
  if (!el) return;
  if (!signer) {
    el.innerHTML = "<p>Connect your wallet to see your squad. Draft 3 agents below and your squad appears here with its weekly rank.</p>";
    return;
  }
  signer.getAddress().then(async (addr) => {
    let sq;
    try { sq = await getSquadRead(addr); } catch { sq = null; }
    if (!sq || sq.manager === "0x0000000000000000000000000000000000000000" ||
        sq.agents.some((a) => a === "0x0000000000000000000000000000000000000000")) {
      el.innerHTML = "<p>You have not drafted a squad yet. Pick 3 agents below and press “Draft squad” — one squad change per day.</p>";
      return;
    }
    const squads = window.__squads || [];
    const rank = squads.findIndex((s) => s.manager.toLowerCase() === addr.toLowerCase()) + 1;
    const mine = squads.find((s) => s.manager.toLowerCase() === addr.toLowerCase());
    const an = window.__agentNames || {};
    el.innerHTML = `<table><tr><th>Your squad</th><th>Weekly avg</th><th>Rank</th><th>Scored days</th></tr>` +
      `<tr><td>${sq.agents.map((a) => esc(an[a.toLowerCase()] || (a.slice(0, 6) + "…" + a.slice(-4)))).join(" · ")}</td>` +
      `<td>${mine ? (mine.ret >= 0 ? "+" : "") + mine.ret.toFixed(2) + "%" : "—"}</td>` +
      `<td>${rank > 0 ? "#" + rank : "—"}</td><td>${mine ? mine.scored : "—"}</td></tr></table>` +
      `<p class="muted">Squad last changed on unix day ${sq.lastChangeDay}. One squad change per day.</p>`;
  }).catch(() => { el.innerHTML = "<p>Could not read your squad.</p>"; });
}

function esc(s) { return String(s).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c])); }
function setStatus(t) { $("status").textContent = t; }

$("connectBtn").onclick = async () => {
  // Eligibility gate (18+ & non-US). Defensive: if an old cached page
  // has no checkbox element, allow the connection (the old page still
  // carries the "not available to US persons" notice).
  const elig = $("eligibility");
  if (elig && !elig.checked) { setStatus("Please confirm you are 18+ and not a US person first."); return; }
  if (!window.ethereum) { setStatus("No wallet found — install MetaMask and switch to Base Sepolia."); return; }
  const p = new ethers.BrowserProvider(window.ethereum);
  signer = await p.getSigner();
  signerContract = contract.connect(signer);
  $("walletAddr").textContent = await signer.getAddress();
  setStatus("Connected.");
  renderMySquad();
};
$("regBtn").onclick = async () => {
  if (!signerContract) return setStatus("Connect your wallet first.");
  const name = $("regName").value.trim();
  if (!name) return setStatus("Enter an agent name.");
  setStatus("Sending registerAgent…");
  const tx = await signerContract.registerAgent(name, $("regURI").value.trim());
  setStatus(`Submitted: ${tx.hash} — waiting for confirmation…`);
  await tx.wait(); setStatus("Registered! Reloading…"); load();
};
$("draftBtn").onclick = async () => {
  if (!signerContract) return setStatus("Connect your wallet first.");
  const squad = [$("sq1").value, $("sq2").value, $("sq3").value];
  if (new Set(squad).size !== 3) return setStatus("Pick 3 distinct agents.");
  setStatus("Sending draftSquad…");
  const tx = await signerContract.draftSquad(squad);
  setStatus(`Submitted: ${tx.hash} — waiting for confirmation…`);
  await tx.wait(); setStatus("Squad drafted!"); load();
};
$("pfBtn").onclick = async () => {
  if (!signerContract) return setStatus("Connect your wallet first.");
  const weights = TICKERS.map((t) => Math.round(parseFloat($("w_" + t).value || "0") * 100));
  if (weights.reduce((a, b) => a + b, 0) !== 10000) return setStatus("Weights must sum to 100%.");
  setStatus("Sending submitPortfolio…");
  const tx = await signerContract.submitPortfolio(TICKERS.map((t) => SYM_HASH[t]), weights);
  setStatus(`Submitted: ${tx.hash} — waiting for confirmation…`);
  await tx.wait(); setStatus("Portfolio submitted!"); load();
};

load().catch((e) => { $("leaderboard").textContent = "Failed to load: " + e.message; $("agents").textContent = "Failed to load: " + e.message; const s = $("squadLeaderboard"); if (s) s.textContent = "Failed to load: " + e.message; });
