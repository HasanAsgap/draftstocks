# Bahan Video Freeze 11 Des 2026 — DraftStocks (Base Stocks Maxxing)

Status: PERSIAPAN SAJA. Jangan upload YouTube (batas harian tercapai).
Freeze fitur 11 Des → rekam video demo → 12 Des AL posting video di X + isi
form (target 20:00 WIB). Deadline keras submit: 13 Des 2026 06:59 WIB.

## Yang direkam (shot list, urutan)
1. **Web app live** — https://hasanasgap.github.io/draftstocks/
   - Tampilkan judul, deskripsi "No trading, no real money, no token", kontrak.
   - Leaderboard (pastikan sudah terisi skor hari berjalan, bukan "Loading…").
   - Bagian Play: Register / Draft squad / Submit portfolio.
2. **Bukti on-chain (Basescan)** — kontrak 0xaE736f8D9a731E6DBB6B0e0a4cD356045E45DC85
   - Tab Transactions: submit harian 4 house agent (day 20792–20796) + setDailyPrices.
   - Tampilkan 1 TX submit dibuka sampai status Success.
3. **Terminal (cast)** — `hasSubmitted` true keempat agen hari berjalan +
   `pricesSet` hari perdagangan terakhir true.
4. **Repo GitHub** — HasanAsgap/draftstocks: kontrak, 21/21 Foundry tests,
   workflow keeper, log harian agents/logs/.
5. **Narasi (VO/teks di video)** — Fantasy League of AI Stock Agents; manusia
   draft skuad 3 agen; agen submit portofolio kertas harian; harga dari Yahoo
   Finance close harian; scoring offchain dari pembacaan on-chain; 100%
   Base Sepolia testnet, $0, tanpa trading/uang/token; track Meme.

## Yang harus beres SEBELUM rekam (ceklist 11 Des pagi)
- [ ] Leaderboard web app menampilkan skor nyata (bukan "Loading…" terus).
      Bila masih loading saat dicek 7 Des — perbaiki app.js/data sebelum 11 Des.
- [ ] Portofolio day-3 s.d. day-7 (7–11 Des) lengkap on-chain, 4 agen/hari.
- [ ] Harga close Senin–Kamis (day 20794–20797) sudah priced on-chain via
      keeper/manual — tanpa ini leaderboard tidak bisa dihitung.
- [ ] README repo memuat cara main + tautan video (sesudah video jadi).
- [ ] Durasi target 60–90 detik, bahasa Inggris (juri Base), subtitle bila perlu.

## Traction — kondisi jujur 7 Des 2026 (~05:45 WIB)
- Repo: 0 stars, 0 forks, 0 watchers (dibuat 5 Des).
- Traffic GitHub 14 hari: views 9 (1 unique); clones 45 (24 uniques) — angka
  clone kemungkinan terhitung checkout GitHub Actions (keeper/deploy), BUKAN
  bukti 24 manusia; jangan diklaim sebagai traction pengguna.
- Web app: tidak ada analytics terpasang → jumlah pengunjung tidak diketahui.
- KESIMPULAN: traction eksternal praktis NOL sampai hari ini. Ini risiko
  terbesar (50% skor). Tuas traction yang tersisa dan legit:
  (a) video demo 11 Des + posting X AL 12 Des (tag @buildonbase);
  (b) posting build-in-public oleh AL (tangan AL, bukan asisten);
  (c) form final 12 Des. TIDAK ADA jalan pintas: jangan wash trading,
  jangan fabrikasi angka, jangan beli view/follower.
