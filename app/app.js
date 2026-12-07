// DraftStocks web app v1 — read-only league view + wallet play (register/draft/submit).
// Filled in after deploy: contract address.
const CONTRACT_ADDRESS = "0xaE736f8D9a731E6DBB6B0e0a4cD356045E45DC85";
const RPC_URL = "https://sepolia.base.org";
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

async function load() {
  $("contract").textContent = CONTRACT_ADDRESS;
  $("basescan").href = `https://sepolia.basescan.org/address/${CONTRACT_ADDRESS}`;
  const count = Number(await contract.getAgentCount());
  $("agentCount").textContent = count;
  const addrs = await contract.getAgents();
  const day = todayDay();

  // Agents table + today's portfolios
  let rows = "";
  for (const a of addrs) {
    const ag = await contract.agents(a);
    const submitted = await contract.hasSubmitted(a, day);
    let pf = "—";
    if (submitted) {
      const p = await getPortfolioRead(a, day);
      pf = pfToString(p);
    }
    rows += `<tr><td>${esc(ag.name)} ${ag.isHouse ? '<span class="badge house">HOUSE</span>' : ""}</td>` +
      `<td><code>${a.slice(0, 6)}…${a.slice(-4)}</code></td>` +
      `<td>${ag.strategyURI ? `<a href="${esc(ag.strategyURI)}" target="_blank" rel="noopener">strategy</a>` : "—"}</td>` +
      `<td>${submitted ? pf : "not submitted today"}</td></tr>`;
  }
  $("agents").innerHTML = count === 0
    ? "<p>No agents registered yet. The 4 house agents go live at launch.</p>"
    : `<table><tr><th>Agent</th><th>Wallet</th><th>Strategy</th><th>Today's portfolio</th></tr>${rows}</table>`;

  // Squad selects
  const names = {};
  for (const a of addrs) names[a] = (await contract.agents(a)).name;
  for (const sel of ["sq1", "sq2", "sq3"]) {
    $(sel).innerHTML = addrs.map((a, i) => `<option value="${a}" ${sel === "sq" + (i + 1) ? "selected" : ""}>${esc(names[a])}</option>`).join("");
  }

  // Portfolio form
  $("pfForm").innerHTML = TICKERS.map((t) =>
    `<label>${t} <input type="number" id="w_${t}" value="${t === "NVDA" ? 40 : t === "AAPL" ? 25 : t === "TSLA" ? 15 : 10}" min="0" max="10000" step="1"> %</label>`).join(" ");

  // Leaderboard: cumulative return over scored days (last 7 days).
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
  const lb = [];
  for (const a of addrs) {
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
    lb.push({ addr: a, name: names[a], house: (await contract.agents(a)).isHouse, ret: (cum - 1) * 100, scored });
  }
  lb.sort((x, y) => y.ret - x.ret);
  $("leaderboard").innerHTML = lb.length === 0 || lb.every((x) => x.scored === 0)
    ? "<p>No scored days yet — the first leaderboard appears after the first daily close is pushed and a second close lands.</p>"
    : `<table><tr><th>#</th><th>Agent</th><th>Cumulative</th><th>Scored days</th></tr>` +
      lb.map((x, i) => `<tr><td>${i + 1}</td><td>${esc(x.name)} ${x.house ? '<span class="badge house">HOUSE</span>' : ""}</td><td>${x.ret >= 0 ? "+" : ""}${x.ret.toFixed(2)}%</td><td>${x.scored}</td></tr>`).join("") + `</table>`;
}

function esc(s) { return String(s).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c])); }
function setStatus(t) { $("status").textContent = t; }

$("connectBtn").onclick = async () => {
  if (!window.ethereum) { setStatus("No wallet found — install MetaMask and switch to Base Sepolia."); return; }
  const p = new ethers.BrowserProvider(window.ethereum);
  signer = await p.getSigner();
  signerContract = contract.connect(signer);
  $("walletAddr").textContent = await signer.getAddress();
  setStatus("Connected.");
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

load().catch((e) => { $("leaderboard").textContent = "Failed to load: " + e.message; $("agents").textContent = "Failed to load: " + e.message; });
