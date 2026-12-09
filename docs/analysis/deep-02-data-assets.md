# Bedah Mendalam Tarteel 02: Data, Aset, Font, Database

> Wilayah: data/aset/font/database saja. Melengkapi `01-tarteel-reference.md`, bukan mengulanginya.
> Metode: inventaris ZIP APK + skema SQLite (salinan sementara di /tmp lime, dibaca read-only) pada 10 Desember 2026 di box lime.
> **Clean-room (koreksi fahmy):** inventaris ini hanya referensi untuk mencari objek/aset **padanan yang sama fungsinya dari sumber berlisensi terbuka**, bukan memakai punya Tarteel. UI/UX Muroqib juga **tidak** dibuat sama persis seperti Tarteel. Tidak ada aset/font/data Tarteel yang diekstrak untuk dipakai ulang; yang dicatat hanya kategori, ukuran, skema, dan hitungan baris.

## 1. Gambaran assets/

APK total 3.405 entri, 265,27 MB tak terkompresi / 188,86 MB terkompresi. `assets/` = 1.900 file, 169,57 MB (64% isi APK).

| Kategori | File | Ukuran | Isi | Padanan terbuka yang disarankan | Buat sendiri? |
|---|---:|---:|---|---|---|
| `assets/fonts/` | 628 | 84,85 MB | Font mushaf per halaman + font teks/UI (rincian §2) | DigitalKhatt (OFL), Amiri Quran / Scheherazade New (OFL 1.1), Inter / Plus Jakarta Sans (OFL), Noto (OFL) | Ikon/dekoratif: ya |
| `assets/data/` | 3 | 58,95 MB | Tiga SQLite (§3) | Tanzil (CC BY 3.0) + QUL untuk teks/layout; quran-align (CC BY 4.0) untuk timing; FTS5 bawaan SQLite (public domain) dibangun sendiri | Skema & pipeline: ya |
| `assets/index.android.bundle` | 1 | 22,30 MB | Bundle JS React Native/Hermes | Tidak ada padanan; ini kode aplikasi mereka | Ya, seluruh kode Muroqib |
| `assets/audio/` | 12 | 2,02 MB | SFX UI .wav (ping, ding, zap, bounce, error, dll.) | Kenney audio (CC0), Freesound filter CC0 | Disarankan ya, biar identitas bunyi beda |
| `assets/net/time4j/` | 1.251 | 1,41 MB | Data kalender/zona waktu Time4J (.properties/.data, termasuk kalender Islam) | `java.time` + tzdata (public domain), ICU4J (lisensi ICU/Unicode) untuk kalender Hijriah | Tidak perlu; pakai library standar |
| `assets/dexopt/` + root lain | 6 | ~0,05 MB | Baseline profile, modules.json, konfigurasi Sentry | Baseline Profile AndroidX (Apache 2.0) bila perlu | Konfigurasi: ya |
| Gambar (png/jpg/webp/svg) | 0 | 0 | **Tidak ada gambar raster/vektor di assets**; visual mushaf murni font, ikon murni font ikon | Material Symbols (Apache 2.0), Lucide (ISC) untuk ikon generik | Ilustrasi/identitas visual: ya |

Pelajaran ukuran: tiga hal menguasai APK — font mushaf (84,85 MB), database (58,95 MB), bundle JS (22,30 MB). Muroqib yang model AI-nya saja sudah diunduh terpisah tidak boleh meniru pola ini; target bundel data+font awal <15 MB sesuai riset aset sebelumnya.

## 2. Font: 626 file font, 84,84 MB

| Kelompok | File | Ukuran | Fungsi teramati | Padanan terbuka | Buat sendiri? |
|---|---:|---:|---|---|---|
| QCF_P001–QCF_P604 | 604 | 66,61 MB | Satu font per halaman mushaf Madinah (glyph per kata, kolom `qpc_v1` rata-rata 1,05 karakter = kode glyph, bukan teks) | Jangan bundel 604 font. Satu font mushaf teks: DigitalKhatt (OFL) / KFGQPC Hafs (lisensi KFGQPC, tanpa modifikasi) / Amiri Quran (OFL). Paket per halaman hanya sebagai unduhan opsional dari sumber QUL bila kelak perlu | Tidak |
| DigitalKhattV2 / Quranic / IndoPak (.otf) | 3 | 14,13 MB | Render mushaf berbasis teks untuk gaya Madinah + IndoPak | DigitalKhatt upstream (OFL) — ambil dari sumber resminya, verifikasi versi & lisensi saat unduh | Tidak |
| NotoNastaliqUrdu (+ varian Tarteel) | 3 | 1,52 MB | Teks Urdu/Nastaliq | Noto Nastaliq Urdu (OFL) dari Google Fonts | Tidak |
| Inter (Regular/Medium/SemiBold/Bold) | 4 | 1,22 MB | UI Latin | Inter (OFL) atau Plus Jakarta Sans (OFL) untuk identitas Indonesia | Tidak |
| AlQuranIndoPakbyQuranWBW | 1 | 0,30 MB | Mushaf IndoPak per kata | DigitalKhatt IndoPak (OFL) / layout IndoPak QUL | Tidak |
| KFGQPC Hafs Uthmanic + Nastaleeq | 2 | 0,47 MB | Teks Utsmani & Nastaleeq | KFGQPC resmi (lisensi KFGQPC) atau Amiri Quran (OFL) | Tidak |
| MehrNastaliqWeb, NotoKufiArabic | 3 | 0,25 MB | Nastaliq/Kufi pendukung | Noto Kufi Arabic (OFL); Nastaliq dari Noto | Tidak |
| BwModelicaSS02 | 2 | 0,11 MB | Font UI/display komersial | Plus Jakarta Sans / Inter (OFL) | Tidak |
| icomoon, TarteelIcons, bismallah, kitab | 4 | 0,25 MB | Ikon aplikasi + dekoratif basmalah/kitab | Material Symbols (Apache 2.0) / Lucide (ISC) untuk ikon generik | **Ya** — ikon khas, logo, dekoratif basmalah/kitab dibuat sendiri agar tidak meniru identitas Tarteel |

Catatan: 604 font QCF lengkap tanpa lubang (halaman 1–604 semua ada, rata-rata ~110 KB/file). Itu harga untuk kesetiaan visual mushaf cetak per halaman. Untuk Muroqib: satu gaya mushaf berbasis teks dulu (bisa highlight per kata/ayat, font kecil), gaya lain unduhan opsional — bukan bundel.

## 3. Tiga database SQLite (skema saja)

Semua page_size 4096, encoding UTF-8, user_version 0. Tidak ada foreign key di ketiganya; relasi dijaga konvensi kolom (surah_number, ayah_number, word_number_all).

### 3.1 `quran-data.sqlite` — 14,12 MB

| Tabel | Baris | Kolom | Catatan |
|---|---:|---|---|
| `words` | 83.668 | surah_number, ayah_number, word_number, word_number_all, uthmani, nastaleeq, indopak, dk_indopak, qpc_v1, dk_v2, dk_v1, qpc_hafs, is_ayah_marker | Inti fondasi per kata; 11,4 MB dari 14,12 MB |
| `qpc_v1_layout` / `qpc_v2_layout` / `qpc_v4_layout` | 9.046 tiap tabel | page, line, type, is_centered, range_start, range_end | Layout 604 halaman × 15 baris |
| `indopak_15_lines_layout` | 9.131 | sama | Layout IndoPak 610 halaman × 15 baris |
| `sqlean_define` | 0 | name (PK), type, body | Sisa tooling sqlean, kosong |

Index: `idx_words_surah_ayah (surah_number, ayah_number)`, `idx_words_word_number_all UNIQUE (word_number_all)`; masing-masing ~0,9 MB.

Fakta struktur `words`:
- 114 surah, 6.236 pasangan (surah, ayat). 77.432 kata isi + 6.236 penanda akhir ayat (`is_ayah_marker=1`, tepat satu per ayat) = 83.668 baris. Jadi penanda ayat diperlakukan sebagai "kata" terakhir tiap ayat.
- Delapan kolom render per kata, semua terisi penuh (83.668 non-null): uthmani, nastaleeq, indopak, dk_indopak, dk_v2, dk_v1, qpc_hafs (rata-rata 7,7–8,0 karakter), dan qpc_v1 (rata-rata 1,05 karakter = kode glyph font per halaman).
- `word_number_all` = urutan global kata; ini jangkar yang dipakai layout (`range_start`/`range_end` per baris) dan penandaan posisi.

Fakta struktur layout: tiap baris mushaf satu record (page, line 1–15, type ∈ {ayah, basmallah, surah_name}, is_centered, rentang word_number_all). Komposisi QPC: 8.820 baris ayat + 112 basmallah + 114 nama surah; IndoPak: 8.905 + 112 + 114. Baris terpusat (centered) 246–275 per gaya (kepala surah/basmallah/penutup).

Padanan terbuka: teks Utsmani dari **Tanzil 1.1 (CC BY 3.0, verbatim + atribusi)**; pemetaan kata & layout halaman dari **QUL** (cek lisensi per item); render satu gaya dengan DigitalKhatt/Amiri (OFL). Skema tabel Muroqib dirancang sendiri mengikuti kebutuhan (satu kolom teks polos untuk pencocokan tasmi' + satu kolom render, bukan delapan kolom gaya).

### 3.2 `reciter-audio-timing.sqlite` — 20,45 MB

| Tabel | Baris | Kolom |
|---|---:|---|
| `ayah_timing` | 93.540 | reciter, surah_number, ayah_number, timings (TEXT) |

Index: `idx_reciter_surah_ayah (reciter, surah_number, ayah_number)` 1,39 MB; tabelnya sendiri 19,05 MB.

Fakta struktur:
- 15 qari (id reciter 13–26 dan 42), masing-masing tepat 6.236 baris = seluruh ayat. 15 × 6.236 = 93.540.
- `timings` = JSON array per ayat, 1–143 entri, tiap entri tepat 3 integer (1.172.787 entri total). Pola tiga integer ini konsisten dengan [indeks kata, mulai ms, selesai ms] — inferensi dari bentuk, bukan dari isi; perlu verifikasi perilaku bila kelak meniru formatnya.
- Panjang teks timings rata-rata 189 karakter, maks 2.482 (ayat terpanjang). Menyimpan JSON dalam TEXT untuk 15 qari = 20 MB; ini kandidat kuat unduhan per qari, bukan bundel.

Padanan terbuka: timing kata **cpfair/quran-align (CC BY 4.0)**; audio streaming/unduh per surah dari **EveryAyah** dengan atribusi (cek ketentuan per qari). Format penyimpanan Muroqib dibuat sendiri: biner ringkas per qari sebagai unduhan opsional, bukan JSON TEXT 15 qari dibundel.

### 3.3 `search-data.sqlite` — 24,38 MB

Tiga tabel virtual FTS5, masing-masing dengan tabel bayangan standar FTS5 (_content, _data, _idx, _docsize, _config):

| Tabel virtual | Baris konten | Tokenizer | Fungsi teramati |
|---|---:|---|---|
| `ayah_index_unicode` | 46.780 | unicode61 remove_diacritics 2, categories 'L*' | Cari ayat toleran harakat |
| `ayah_index_trigram` | 46.780 | trigram | Cari substring/potongan kata Arab |
| `surah_index` | 3.008 | unicode61 remove_diacritics 2, categories 'L*' | Cari nama surah |

Skema virtual: `term, key UNINDEXED`. 46.780 = 7,5× jumlah ayat (6.236) — inferensi: indeks per kata/frasa, bukan per ayat; kunci pastinya tidak disalin. Biaya: konten terduplikasi di dua indeks ayat (5,43 MB ×2) + data trigram 8,71 MB. Total 24,38 MB hanya untuk pencarian.

Padanan terbuka: **FTS5 bawaan SQLite (public domain)** dibangun sendiri dari teks Tanzil saat build/first-run; tokenizer unicode61 + trigram tersedia bawaan. Tidak perlu bundel 24 MB: indeks bisa dibangun di perangkat dari teks yang sudah dibundel, atau satu indeks saja untuk MVP.

## 4. Pelajaran buat Muroqib

1. **Fondasi per kata adalah keputusan benar.** Satu baris per kata + `word_number_all` global + penanda ayat sebagai baris membuat highlight, hidden-words, koreksi tasmi', dan statistik kesalahan menunjuk objek yang sama. Muroqib meniru *pola* ini dengan skema sendiri yang lebih ramping: teks polos (untuk pencocokan ASR) + satu bentuk render, bukan delapan kolom gaya.
2. **Layout sebagai data, bukan gambar.** Record per baris (page, line, type, centered, rentang kata) membuat mushaf bisa di-render teks dan di-highlight. Ambil layout dari QUL, satu gaya dulu (604 halaman Madinah), IndoPak menyusul sebagai unduhan.
3. **Font per halaman adalah jebakan ukuran.** 66,61 MB untuk QCF + 14,13 MB DigitalKhatt. Muroqib: satu font mushaf teks OFL dibundel (±beberapa MB), gaya lain unduhan opsional.
4. **Timing audio jangan dibundel massal.** 15 qari = 20,45 MB JSON. Muroqib: timing per qari unduhan opsional seiring audionya, format biner ringkas rancangan sendiri, sumber quran-align CC BY 4.0.
5. **FTS dibangun, bukan dibundel.** Dua indeks ayat + trigram = 24,38 MB. Muroqib: bangun FTS5 dari teks lokal (satu indeks unicode61 remove_diacritics untuk MVP, trigram bila terbukti perlu).
6. **Tidak ada gambar, tidak ada audio murottal, tidak ada model ML di APK.** Visual = font, SFX = 12 wav kecil, sisanya server/CDN. Muroqib berbeda secara sadar: model tasmi' lokal (diunduh saat pertama tasmi'), audio streaming/unduh per surah, ilustrasi & ikon dibuat sendiri.
7. **Data kalender tidak perlu 1.251 file.** Pakai java.time/tzdata + ICU4J bila butuh Hijriah.

## 5. Batas clean-room

- Yang diambil: pola arsitektur data (per kata, layout per baris, timing per qari, FTS5 dua tokenizer) dan pelajaran ukuran.
- Yang tidak diambil: isi database, font, SFX, ikon, bundle, dan tampilan/UI-UX Tarteel.
- Semua padanan di atas dari sumber terbuka; lisensi tiap sumber diverifikasi ulang saat benar-benar diunduh untuk Muroqib.
