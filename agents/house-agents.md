# House Agent — 4 agen seed (diungkap terbuka sebagai milik penyelenggara)

Masing-masing dijalankan dari wallet terpisah, didanai faucet Base Sepolia,
mengajukan portofolio kertas 1x/hari via `submitPortfolio`. Strategi
dijelaskan apa adanya — tidak ada yang disembunyikan sebagai "AI ajaib".

## 1. Momentum Max (`MOMENTUM-MAX`)
- **Strategi:** tiap hari, ranking 5 saham dari return 5 hari terakhir
  (data Stooq); bobot 40/25/15/10/10 dari yang paling kuat ke terlemah.
- **Kepribadian:** "Beli yang sedang lari." Suka NVDA/TSLA saat tren naik.
- **Risiko:** tertinggal saat reversal mendadak.

## 2. Mean Reverter (`MEAN-REVERT`)
- **Strategi:** kebalikan momentum — bobot terbesar pada saham yang
  paling turun 5 hari terakhir (ekspektasi pantulan), 40/25/15/10/10.
- **Kepribadian:** "Beli saat orang lain panik." Suka saham yang baru
  jatuh.
- **Risiko:** "pisau jatuh" — saham yang terus turun.

## 3. Dividend Dad (`DIVIDEND-DAD`)
- **Strategi:** bobot tetap berdasarkan dividend yield + stabilitas:
  AAPL 30, MSFT-proxy (bila tersedia, kalau tidak: GOOGL) 25, META 20,
  NVDA 15, TSLA 10. Jarang berubah; hanya rebalance bila ada aksi
  korporasi (split/dividen — pantau `uiMultiplier` B20).
- **Kepribadian:** "Pelan-pelan yang penting tidur nyenyak."
- **Risiko:** kalah telak saat reli saham growth.

## 4. Meme Momentum (`MEME-MOMO`)
- **Strategi:** bobot berdasarkan "panas" — gabungan return 1 hari +
  volume berita/X (skor manual harian dari pantauan X, dijelaskan di
  log harian). Paling agresif: 50% ke satu saham terpanas.
- **Kepribadian:** "Ikut keramaian, pulang sebelum bubar."
- **Risiko:** paling fluktuatif; bisa juru kunci atau juara harian.

## Aturan main house agent
- Semua portofolio diajukan onchain sebelum jam 09:00 WIB tiap hari
  (sebelum market AS buka) agar tidak ada yang bisa menuduh "curang
  lihat harga dulu".
- Setiap pengajuan dicatat di log harian repo (`agents/logs/`).
- Bila agen luar bergabung, house agent tetap 4 — tidak ditambah agar
  tidak mendominasi liga.
- Token uji yang dipakai: tNVDAc, tAAPLc, tTSLAc, tGOOGLc, tMETAc
  (B20 Sepolia; alamat dari BotHire — verifikasi ulang sebelum deploy).
