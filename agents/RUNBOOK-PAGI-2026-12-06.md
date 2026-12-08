# Runbook Pagi — Minggu 6 Des 2026 (submit portofolio day-2, day UTC 20793)

Target: ke-4 house agent submit SEBELUM 09:00 WIB. Semua perintah dari
`~/workspace/base-stocks-maxxing/`. Key TIDAK PERNAH di-echo / ditulis ke file/log;
`scripts/ops.sh` membaca key dari `hidden_files/wallets/*.json` (chmod 600).

## 0. Prasyarat waktu (WIB)
- 04:00 WIB: pasar AS tutup (21:00 UTC 5 Des) → close Jum'at 5 Des tersedia di Yahoo.
- 05:00–07:00 WIB: ambil harga + hitung bobot + submit. 07:00–09:00 WIB: verifikasi.
- 11:30 WIB: keeper GitHub terjadwal (04:30 UTC) push harga day 20792. Pantau
  run-nya; bila 429 lagi → push manual lokal (langkah 4).

## 1. Ambil close 5 Des dari Yahoo (VM lokal — terbukti tidak 429)
```bash
cd ~/workspace/base-stocks-maxxing
for s in NVDA AAPL TSLA GOOGL META; do
  curl -s -m 15 -A "Mozilla/5.0" "https://query1.finance.yahoo.com/v8/finance/chart/$s?range=5d&interval=1d" \
  | python3 -c "import json,sys; d=json.load(sys.stdin); r=d['chart']['result'][0]; t=r['timestamp']; c=r['indicators']['quote'][0]['close']; print('$s', t[-1]//86400, c[-1])"
done
```
Harus keluar day `20792` untuk kelimanya. Bila keluar 20791 → close 5 Des belum
masuk Yahoo; tunggu 30 mnt dan ulangi (jangan submit pakai harga basi tanpa catat).

## 2. Tentukan bobot day-2 (ikuti logika day-1, tiap baris jumlah = 10000)
Urutan bobot: [NVDA, AAPL, TSLA, GOOGL, META].
- Momentum Max: overweight 2 saham dengan return 5d tertinggi (day-1: GOOGL 4000, TSLA 2500).
- Mean Reverter: overweight saham dengan koreksi 1d terbesar (day-1: NVDA 4000).
- Dividend Dad: overweight AAPL + GOOGL/META (day-1: AAPL 3000, GOOGL 2500).
- Meme Momentum: overweight saham paling ramai dibicarakan / momentum (day-1: AAPL 5000).
Hitung return 1d & 5d dari data Yahoo langkah 1; catat harga + return + bobot
ke `agents/logs/2026-12-06.md` SEBELUM submit.

## 3. Submit (satu perintah per agen)
```bash
export CONTRACT=0xaE736f8D9a731E6DBB6B0e0a4cD356045E45DC85 RPC_URL=https://sepolia.base.org
./scripts/ops.sh submit momentum-max  <w1> <w2> <w3> <w4> <w5>
./scripts/ops.sh submit mean-revert   <w1> <w2> <w3> <w4> <w5>
./scripts/ops.sh submit dividend-dad  <w1> <w2> <w3> <w4> <w5>
./scripts/ops.sh submit meme-momo     <w1> <w2> <w3> <w4> <w5>
```
Tiap perintah mencetak transactionHash → catat + cek di
https://sepolia.basescan.org/tx/<hash> (status sukses).

## 4. Verifikasi (wajib sebelum 09:00 WIB)
```bash
export PATH="$HOME/.foundry/bin:$PATH"
C=0xaE736f8D9a731E6DBB6B0e0a4cD356045E45DC85; R=https://sepolia.base.org
for a in 0x4b99866256b72D3F228069511aeD4d8A03FD9BAC 0x4b99c2ac2D89f0e773E68ee77F224c6360c52773 0x4AFB1dACD4FeaFB0184f3E3BFcf9111b0aE725F7 0x566BFE5Bd41e78C3C8DE0D29Dd7E35336b57f4d1; do
  echo -n "$a day20793: "; cast call $C "hasSubmitted(address,uint256)(bool)" $a 20793 --rpc-url $R
done
```
Keempatnya harus `true`. Bila ada `false` → cek TX-nya gagal/pending; ulangi
submit agen itu (kontrak tolak bila sudah submit — aman di-retry).
Opsional: cek saldo `cast balance <addr> --rpc-url $R --ether` (ekspektasi ~0.00999 ETH).

## 5. Keeper harga day 20792 (setelah 11:30 WIB)
- Cek `gh run list --repo HasanAsgap/draftstocks --limit 3`; bila run keeper
  terbaru sukses → `cast call <C> "pricesSet(uint256)(bool)" 20792` harus `true`.
- Bila gagal 429 lagi → push manual lokal (Yahoo lokal berfungsi):
```bash
cd ~/workspace/base-stocks-maxxing
export CONTRACT=0xaE736f8D9a731E6DBB6B0e0a4cD356045E45DC85 RPC_URL=https://sepolia.base.org
export PRIVATE_KEY=$(python3 -c "import json;print(json.load(open('hidden_files/wallets/deployer.json'))['data'][0]['private_key'])")
export PATH="$HOME/.foundry/bin:$PATH"
python3 scripts/keeper.py   # hanya push bila pricesSet(20792)=false; jangan redirect output ke file
unset PRIVATE_KEY
```
- Catat TX + hasil ke `agents/logs/2026-12-06.md`.

## 6. Bila ada yang gagal
- Yahoo lokal 429 juga → tunggu 15 mnt, coba host query2 (`query2.finance.yahoo.com`);
  JANGAN pakai Stooq tanpa arahan parent/AL (butuh persetujuan, tertahan).
- Saldo deployer < 0.002 ETH → faucet Google Cloud Web3 retry (limit 1 drip/akun/hari,
  reset ~15:07 WIB 6 Des) atau minta parent/AL; jangan danai dari key lama yang burned.
