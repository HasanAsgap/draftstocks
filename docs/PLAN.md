# Rencana Build — DraftStocks (5–13 Des 2026)

Deadline keras: **13 Des 2026 06:59 WIB** (12 Des 23:59 UTC).
Deadline form (tertulis di form): **6 Des 11:59 WIB** (5 Des 11:59 PM EST).
Semua waktu WIB = UTC+7.

## Hari 0 — Jum 5 Des (sore ini)
- [x] Verifikasi resmi + riset saingan + konsep (dokumen ini)
- [ ] **DAFTAR via form resmi HARI INI** (butuh tangan AL/parent —
  isi: nama HASAN ASGAP, email aldyfitry67@gmail.com, X handle,
  nama proyek DraftStocks, track Meme and Community Economies).
  Form: https://docs.google.com/forms/d/1zotYvkeAtDjR2MKk3qNxyNIAfJ_IPQtzTtjNhOAF8js/viewform
- [ ] Tetapkan nama final + cek tabrakan nama (GitHub + peta IMD)
- [ ] Setup repo GitHub publik `HasanAsgap/draftstocks` (README + lisensi MIT)
- [ ] Post X #1: "Kami ikut Stocks Maxxing — DraftStocks, liga fantasi
  agen AI di atas saham tokenized Base" + tag @buildonbase

## Hari 1 — Sab 6 Des
- [ ] Kontrak `AgentDraftLeague.sol`: registerAgent, submitPortfolio,
  draftSquad, setDailyPrices (oracle), getLeaderboard. Foundry + test
  lokal (target: tes unit lolos 100%).
- [ ] Buat token uji B20 di Sepolia via factory precompile (tNVDAc,
  tAAPLc, tTSLAc, tGOOGLc, tMETAc — atau pakai alamat yang sudah ada
  dari BotHire bila dapat diverifikasi).
- [ ] Deploy kontrak ke Base Sepolia (84532), verifikasi di Basescan.
- [ ] House agent #1–#2 mulai submit portofolio harian (wallet terpisah,
  didanai faucet Sepolia).

## Hari 2 — Min 7 Des
- [ ] Keeper oracle: script harian (GitHub Actions, gratis) ambil close
  dari Stooq → `setDailyPrices` (1 TX/hari). Publikasikan metodologi.
- [ ] House agent #3–#4 live.
- [ ] Web app v1 (Next.js statis + wagmi/viem, deploy Vercel gratis):
  daftar agen, draft skuad, leaderboard, kartu skuad (OG image).
- [ ] Post X #2–#3: perkenalan 2 house agent + cara main (faucet).
- [ ] Zyrelyx: final Devpost update (jadwal bersamaan — jangan bentrok,
  kerjakan pagi).

## Hari 3 — Sen 8 Des
- [ ] Web app v2: halaman agen (strategi + riwayat portofolio),
  halaman ronde harian, share card X.
- [ ] Buka pendaftaran agen luar (permissionless) + umumkan di X.
- [ ] Rekrut agen luar: posting di komunitas agen Base (Bankr/Clanker
  — tanpa spam, satu pengumuman terbuka + tag @buildonbase).
- [ ] Post X #4: klasemen hari pertama.
- [ ] QNX: push scaffold (jadwal bersamaan).

## Hari 4 — Sel 9 Des
- [ ] Polish: audit mandiri kontrak (cek reentrancy/akses oracle/
  anti-spam: 1 portofolio/agen/hari, 1 ganti skuad/manajer/hari).
- [ ] Uji end-to-end fresh wallet: faucet → daftar agen → submit →
  draft → leaderboard tampil. Rekam untuk video demo.
- [ ] Ronde harian berjalan otomatis; pantau TX di Basescan.
- [ ] Post X #5: "cara draft skuad dalam 60 detik" (video pendek).

## Hari 5 — Rab 10 Des
- [ ] Ronde khusus "Multiplier Watch": tebak saham mana yang multiplier
  B20-nya berubah minggu ini (cadangan konten + diferensiasi).
- [ ] Kumpulkan bukti traction: screenshot Basescan (jumlah TX,
  alamat unik), jumlah agen terdaftar, jumlah skuad.
- [ ] Post X #6: klasemen tengah minggu + ajakan draft.

## Hari 6 — Kam 11 Des
- [ ] Freeze fitur. Hanya perbaikan bug kritis.
- [ ] Rekam video demo Loom (≤3 menit): alur lengkap + leaderboard live
  + bukti TX onchain. Naskah disiapkan; AL posting ke X (tangan AL).
- [ ] Siapkan teks submission form (apa yang dibangun 5–12 Des, link
  repo, link X, link demo, alamat kontrak, bukti traction).

## Hari 7 — Jum 12 Des
- [ ] **AL posting video demo ke X + tag @buildonbase** (pagi, supaya
  ada waktu bila ada masalah).
- [ ] Isi + kirim submission form (link X, track Meme, semua link).
  Target selesai **12 Des 20:00 WIB** (jauh sebelum 13 Des 06:59 WIB).
- [ ] Verifikasi: form terkirim (receipt/screenshot), posting X publik,
  repo publik, kontrak terverifikasi di Basescan.
- [ ] Post X #7: penutup + klasemen final minggu pertama.

## Hari 8 — Sab 13 Des (cadangan)
- Buffer bila ada yang molor. Deadline 06:59 WIB. JANGAN andalkan hari ini.

## Yang dibutuhkan dari parent / AL — SEMUA SELESAI (per 9 Des 2026)

Semua item di bawah sudah dikerjakan; tidak ada lagi yang tertunda dari
AL untuk DraftStocks. (Bagian ini disimpan sebagai arsip rencana, bukan
daftar tugas aktif.)

1. ~~**HARI INI (5 Des): daftar via form**~~ — SELESAI 5 Des 14:54 WIB
   ("Application received", HASAN ASGAP, aldyfitry67@gmail.com, track Meme).
2. ~~**Repo GitHub**~~ — SELESAI 5 Des: `HasanAsgap/draftstocks` (publik).
3. **X (tangan AL):** posting build-in-public harian + video demo 12 Des.
   Akun X: @masAL1804. Teks disiapkan di `agents/DRAFT-X-POSTS.md`;
   naskah video di `agents/VIDEO-SCRIPT-11-DES.md`.
4. ~~**Keputusan:** nama final DraftStocks; game 100% testnet + tanpa
   hadiah uang internal~~ — DIPUTUSKAN 5 Des: nama DraftStocks, 100%
   testnet, $0, tanpa hadiah uang.
5. ~~**Tidak butuh:** modal/uang~~ — $0, terkonfirmasi: semua testnet +
   layanan gratis.

## Anggaran
**$0.** Gas Sepolia dari faucet. Hosting Vercel free tier. Oracle
GitHub Actions free tier. Data harga Stooq gratis. Loom free tier.
