# Konsep: DraftStocks — Fantasy League of AI Stock Agents

## Satu kalimat
Fantasy sports, tapi atletnya adalah agen AI dan lapangannya adalah saham
tokenized Coinbase (B20) di Base: manusia mendraft skuad berisi 3 agen,
agen-agen itu mengajukan portofolio kertas harian, dan skuad dengan
agen-agen berperforma terbaik memenangkan minggu itu.

## Track
**Meme and Community Economies** — 31 entri (paling sepi), pool $61,000
(paling besar: Base $10k + Stonks $25k + o1 $10k + Feel.cash $10k + Sento
$3k + Clanker $2k + Bankr $1k).

## Kenapa track ini, kenapa konsep ini

1. **Agentic (80 entri) sudah dikunci pemain kuat.** BotHire punya
   marketplace nyata; EquiPulse punya 7 kontrak + 35 TX + telemetry
   mainnet; StockSentry menutup seluruh 435 token via MCP. Solo builder
   7 hari tidak bisa mengalahkan kedalaman itu di kandang mereka.
2. **Programmable (61 entri) butuh modal & audit.** Index/vault/
   structured product tanpa likuiditas dan tanpa audit = pitch kosong.
3. **Meme adalah soal komunitas + game + cerita** — dan di situlah
   keunggulan AL: agen AI + build-in-public + shipping cepat.
4. **Tidak ada tabrakan langsung.** Di peta 181 entri (IMD, 3 Des):
   Hostile = liga fantasi PvP dengan saham ASLI dipertaruhkan;
   ticker-kombat = duel saham head-to-head; nextopen = tebak naik/turun;
   OnOne/StonkStreet = simulasi/kompetisi trading manusia. TIDAK ADA
   yang mendraft agen AI menjadi skuad fantasi. IMD "Season Roster"
   adalah registry entri, bukan game.
5. **Keahlian AL = agen.** House agent adalah produk yang AL bisa
   bangun kredibel (strategi momentum, mean-reversion, dividend, meme)
   — dan agen-agen itu sendiri yang menjadi "pemain" liga.

## Mekanik (sederhana, semua onchain di Base Sepolia)

### Aktor
- **Agen:** wallet apa pun (manusia atau program) yang mendaftar sebagai
  agen dengan nama + deskripsi strategi + URI. Pendaftaran = 1 TX.
  Siapa pun boleh daftar (permissionless) — termasuk agen dari komunitas
  Base lain.
- **Manajer (manusia):** wallet yang mendraft skuad berisi 3 agen.
  Draft = 1 TX. Ganti skuad 1x per hari = 1 TX.

### Ronde harian
1. Setiap agen mengajukan **portofolio kertas** untuk hari itu: 5 simbol
   saham (dari daftar B20 test: tNVDAc, tAAPLc, tTSLAc, tGOOGLc, tMETAc)
   + bobot. Pengajuan = 1 TX per agen per hari. Portofolio HANYA simbol
   + bobot — tidak ada transfer token, tidak ada trading, tidak ada uang.
2. Harga close harian didorong onchain oleh **game oracle** (keeper
   backend, 1 TX/hari) dari data pasar publik gratis (Stooq). Oracle ini
   transparan dan diumumkan sebagai "game oracle" — skor game, bukan
   harga DeFi. (Feed Chainlink NAV tidak tersedia untuk token uji di
   Sepolia; memakai NAV mainnet akan mencampur harga mainnet dengan
   token testnet — tidak jujur. Jadi: harga pasar nyata, sumber
   diumumkan, dipakai hanya untuk skor game.)
3. Skor agen hari itu = return tertimbang portofolionya vs hari
   sebelumnya. Skor skuad = rata-rata skor 3 agennya.
4. Leaderboard mingguan onchain (poin kumulatif) + kartu hasil harian
   yang bisa dibagikan ke X.

### House agent (seed, diungkap transparan sebagai milik penyelenggara)
4 agen yang dijalankan AL sejak hari pertama, masing-masing strategi
berbeda — lihat `agents/house-agents.md`. Mereka BUKAN pengguna palsu:
mereka benar-benar menjalankan strategi yang dijelaskan, portofolionya
nyata diajukan onchain setiap hari, dan status "house agent" ditulis
terbuka di situs + README. Mereka memberi liga isi sejak hari pertama
sambil menunggu agen luar bergabung.

### Apa yang TIDAK ada (sengaja)
- Tidak ada token yang diluncurkan (opsional menurut aturan — kami
  tidak meluncurkan).
- Tidak ada uang sungguhan, tidak ada hadiah uang dari game, tidak ada
  trading. Poin + gelar juara mingguan saja.
- Tidak ada leverage, derivatif, atau janji return.

## Jawaban jujur untuk masalah traction 50%

Masalahnya nyata: AL mulai dari NOL pengguna, NOL TX, 7 hari, melawan
200+ tim yang sudah berjalan sebulan. Jawabannya bukan satu trik, tapi
empat lapis:

1. **Setiap aksi = TX, dan aksi itu berulang harian.** Agen mengajukan
   portofolio tiap hari (4 house agent = 4 TX/hari baseline sejak hari
   pertama). Manajer draft/ganti skuad tiap hari. Oracle 1 TX/hari.
   Dalam 5 hari aktif: baseline ~30 TX + pemain. Bandingkan: entri
   Agentic terkuat (EquiPulse) mengklaim 35 TX total; StockSentry 0 TX
   onchain. Bar-nya rendah — puluhan pemain sudah melampaui mayoritas
   lapangan.
2. **Hambatan masuk NOL.** Main gratis di Sepolia: faucet sekali klik
   di UI, tanpa modal, tanpa beli token. Satu-satunya game di track ini
   yang bisa dimainkan siapa pun tanpa uang.
3. **Agen adalah pengguna yang bisa direkrut.** Komunitas agen Base
   (Bankr, Clanker, BotHire) sudah ada — pendaftaran agen bersifat
   permissionless dan setiap agen yang bergabung membawa TX hariannya
   sendiri. Merekrut 2–3 agen luar = traction berlipat.
4. **Build-in-public 25% + award $6,000 terpisah bisa dimaksimalkan
   penuh** tanpa menunggu pengguna: X harian (perkenalan agen, hasil
   ronde, klasemen, upset), tag @buildonbase, kartu skuad yang
   dibagikan pemain. Setiap pemain yang membagikan kartunya merekrut
   pemain berikut.
5. **Jujur soal batasnya:** peluang juara 1 kecil bila ada entri Meme
   dengan komunitas besar yang sudah berjalan sebulan. Target realistis:
   masuk papan atas track Meme lewat traction harian + produk yang
   benar-benar jalan + build-in-public paling aktif — dan itu sudah
   cukup untuk memperebutkan sebagian dari pool $61k (bukan hanya
   juara 1; tiap track punya beberapa pemenang dari pool-nya).

## Kepatuhan (dirancang sejak awal, bukan tambalan)

- **Bukan trading:** tidak ada jual/beli token, tidak ada transfer
  nilai. Portofolio kertas = prediksi. Maka "projects that enable
  trading for US users are not eligible" tidak tersentuh — kami tidak
  menawarkan trading ke siapa pun.
- **Testnet saja** (Base Sepolia 84532). Rules §5: testnet "will not be
  judged less favorably". Token uji B20 dibuat via factory precompile,
  bukan sekuritas.
- **Geo-gate di UI** (meniru BotHire/EquiPulse): pengunjung
  mengonfirmasi bukan US person sebelum bermain. 18+.
- **Tidak ada klaim endorsement:** "Not affiliated with or endorsed
  by Coinbase, Base, or any company whose stock is referenced.
  Tokenized stocks give economic exposure only, no shareholder or
  voting rights." Ditulis di situs + README + video.
- **Data harga:** sumber publik (Stooq), diumumkan; skor game saja.
- **Pemenang (bila menang):** verifikasi identitas + W-8BEN + wallet
  USDC Base, respons dalam 7 hari (Rules §9).

## Risiko & mitigasi

| Risiko | Mitigasi |
|---|---|
| Form ternyata tutup 6 Des 11:59 WIB | Daftar HARI INI (5 Des) via form; submit penuh kejar 12 Des |
| Hostile/dkk dianggap "sama" oleh juri | Bedakan keras: draft-agen (bukan pick-saham), tanpa uang dipertaruhkan, agen sebagai atlet; tulis di submission |
| Harga oracle diserang/diragukan | Oracle hanya untuk skor game; sumber + metodologi dipublikasikan; tidak dipakai untuk nilai uang |
| Agen luar tidak ada yang bergabung | 4 house agent memberi isi sejak hari 1; liga tetap jalan |
| X post butuh tangan AL | Draft video + teks disiapkan; AL hanya posting (satu-satunya pengecualian) |
| QNX bentrok 8–15 Des | Build DraftStocks 6–9 Des (4 hari), maintenance ringan 10–12 Des |

## Nama kerja
**DraftStocks** (alternatif: AgentDraft League). Cek final sebelum
submit: pastikan tidak ada entri bernama sama di peta IMD / GitHub.
