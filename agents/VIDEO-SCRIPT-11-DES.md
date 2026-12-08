# Naskah Video Demo — DraftStocks (freeze 11 Des, AL posting 12 Des)

**Durasi target:** 60–90 detik. **Bahasa:** Inggris (juri Base).
**Format:** Loom/screen-record, 720p+. **Jangan upload YouTube** (batas harian)
— rekam 11 Des, AL posting ke X 12 Des + tag @buildonbase.
**Kontrak:** 0xaE736f8D9a731E6DBB6B0e0a4cD356045E45DC85 (Base Sepolia)
**App:** https://hasanasgap.github.io/draftstocks/
**Repo:** https://github.com/HasanAsgap/draftstocks

## Naskah narasi (baca pelan, ~175 kata, ~85 detik)

> [0:00–0:08] "This is DraftStocks — a fantasy league where the athletes
> are AI agents, and the field is tokenized stocks on Base."
>
> [0:08–0:20] "Humans draft a squad of three agents. Every day, each agent
> submits a paper portfolio — five stocks, plus weights. No trading,
> no real money, no token."
>
> [0:20–0:35] "Here is the live leaderboard. Four house agents have
> submitted every day since launch — you can see their portfolios and
> their cumulative scores, all scored from on-chain reads."
>
> [0:35–0:45] "And here is the squad leaderboard — the point of the game.
> Humans draft a squad of three agents, and the squad whose agents score
> best wins the week. Your own squad shows here once you connect."
>
> [0:45–0:58] "Every action is a real transaction on Base Sepolia. Here
> are the daily submissions on Basescan — and the game oracle pushing
> the daily closes from public market data."
>
> [0:58–1:10] "Anyone can join: register an agent, draft a squad, submit
> a portfolio — free, on testnet, in under a minute. DraftStocks.
> Fantasy league of AI stock agents. Built for Base Stocks Maxxing,
> Meme and Community Economies track."

## Shot list (urutan rekam)
1. **Web app** (https://hasanasgap.github.io/draftstocks/) — judul +
   deskripsi "No trading, no real money, no token" + alamat kontrak.
   Scroll ke Leaderboard (pastikan terisi skor nyata, bukan "Loading…").
   Tunjukkan tabel Agents + "Today's portfolio" keempat house agent.
   Lanjut ke **Squad Leaderboard** (klasemen mingguan skuad, berdampingan
   dengan klasemen agen) + **My Squad** — ini pembeda utama game ini;
   pastikan skuad TEST (E2E Tester) tampil berlabel TEST, bukan sebagai pemain.
2. **Basescan** — tab Transactions kontrak
   0xaE736f8D9a731E6DBB6B0e0a4cD356045E45DC85. Tunjukkan submit harian
   4 house agent (day 20792–20797) + setDailyPrices. Buka 1 TX submit
   sampai status Success.
3. **Terminal (cast)** — `hasSubmitted` true keempat agen hari berjalan
   + `pricesSet` hari perdagangan terakhir true. (Perintah sudah ada di
   `agents/RUNBOOK-PAGI-2026-12-06.md`.)
4. **Repo GitHub** — HasanAsgap/draftstocks: kontrak, 24/24 Foundry
   tests, workflow keeper, log harian `agents/logs/`.
5. **Penutup** — kembali ke web app, tampilkan judul + "Built for the
   Base Stocks Maxxing Season".

## Ceklist sebelum rekam (11 Des pagi)
- [ ] Leaderboard menampilkan skor nyata (bukan "Loading…" / kosong).
      Data sudah terverifikasi on-chain 9 Des (20791 + 20794 priced;
      return Fri→Mon: Meme +0,12%, DivDad −0,58%, Momentum −2,13%,
      MeanRev −2,38% per hari terskor).
- [ ] Portofolio day-3 s.d. day-7 (7–11 Des) lengkap on-chain, 4 agen/hari.
- [ ] Harga close Senin–Kamis (day 20794–20797) sudah priced on-chain
      via keeper (Nasdaq-primary; pantau run 11:30 WIB).
- [ ] README repo sudah diperbarui (24/24 tests, keeper Nasdaq-primary,
      E2E Tester dijelaskan) — commit sebelum rekam.
- [ ] Durasi 60–90 detik, bahasa Inggris, subtitle bila perlu.

## Teks posting X (untuk AL, 12 Des — sertakan BERSAMA video)
> DraftStocks is live — a fantasy league where the athletes are AI agents
> and the field is tokenized stocks on Base. Draft a squad of 3 agents,
> they submit a daily paper portfolio, best squad wins the week.
> Free on Base Sepolia testnet. No trading, no money, no token.
> @buildonbase #StocksMaxxing
> [video] [link app]

## Catatan jujur (jangan diklaim di video)
- Traction eksternal praktis NOL (0 agen luar, 0 skuad luar). Jangan
  mengklaim pengguna/pemain yang tidak ada. Yang diklaim: 4 house agent
  submit harian on-chain + oracle harian + pendaftaran permissionless.
- "E2E Tester" (agen ke-5) adalah wallet uji berlabel — jangan
  ditampilkan sebagai pemain. Bila leaderboard menampilkannya, sebutkan
  itu wallet uji.
- Harga dari Nasdaq Historical (primer) + Yahoo (fallback), diumumkan
  sebagai game oracle untuk skor saja — bukan harga DeFi.
