# Blueprint Database dan Aset Data Muroqib

Hasil REA tuntas bagian aset/database aplikasi referensi (Tarteel 5.83.7, laporan `docs/analysis/deep-02-data-assets.md`), dibandingkan sumber gratis/terbuka, lalu disusun ulang dengan skema sendiri. Clean-room: pola susunannya dipelajari, isi data dan asetnya tidak disalin. Muroqib full free dan open source, jadi setiap sumber wajib jelas lisensinya.

## 1. Cara aplikasi referensi menyusunnya (hasil REA)

| Bagian | Isi teramati | Ukuran |
|---|---|---|
| `quran-data.sqlite` | `words` 83.668 baris (77.432 kata + 6.236 penanda ayat), 8 kolom render; 4 tabel layout QPC v1/v2/v4 (604 halaman) dan IndoPak (610 halaman) | 14,12 MB |
| `reciter-audio-timing.sqlite` | `ayah_timing` 93.540 baris = 15 qari x 6.236 ayat, timing kata JSON per ayat | 20,45 MB |
| `search-data.sqlite` | 3 tabel FTS5 (unicode, trigram, surah), 46.780 baris konten | 24,38 MB |
| Font mushaf | QCF per halaman 604 file + DigitalKhatt 3 varian + lain-lain, total 626 file | 84,84 MB |
| Audio murottal | tidak dibundel, streaming CDN per ayat | 0 |
| Koreksi AI | tidak lokal, streaming server | 0 |
| SFX/ikon/ilustrasi | 12 wav, ikon font, gambar raster di res | ±26 MB |

Pelajaran polanya: fondasi per kata + layout per baris adalah kunci reader dan koreksi per kata. Pemborosan yang tidak ditiru: 604 font halaman dibundel, timing 15 qari dibundel, indeks pencarian 24 MB dibundel.

## 2. Perbandingan sumber gratis/terbuka

| Kebutuhan | Sumber | Lisensi | Keputusan Muroqib |
|---|---|---|---|
| Teks Utsmani | Tanzil Uthmani 1.1 (tanzil.net) | CC BY 3.0, verbatim saja, atribusi + tautan wajib, teks tidak boleh diubah | Dipakai apa adanya, blok copyright dipertahankan, atribusi di layar Tentang |
| Data per kata, layout mushaf, mutasyabihat, morfologi | Quranic Universal Library, qul.tarteel.ai, repo github.com/TarteelAI/quranic-universal-library | Kode MIT; data per resource, layout dinyatakan bebas dibundel offline termasuk komersial, atribusi dianjurkan | Sumber utama layout 604 halaman dan data per kata; cek lisensi tiap resource yang diambil, catat di atribusi |
| Font mushaf teks | DigitalKhatt, Amiri Quran, Scheherazade New | OFL 1.1 | Satu dibundel (DigitalKhatt), gaya lain unduhan opsional |
| Font mushaf KFGQPC/QCF per halaman | King Fahd Complex | Lisensi KFGQPC: gratis pakai/salin/distribusi, tanpa jual, tanpa modifikasi | Opsional unduhan, tidak dibundel 604 file |
| Terjemahan + tafsir Indonesia | API Qur'an Kemenag/LPMQ, quran-api.kemenag.go.id (Mushaf Standar Indonesia) | Layanan resmi untuk developer; ketentuan bundel offline dan tanda tashih perlu konfirmasi tertulis ke LPMQ | Jalur resmi; sebelum rilis minta konfirmasi bundel + tashih. Cadangan prototipe: dataset komunitas, tidak untuk rilis tanpa izin penerbit |
| Timing kata audio | cpfair/quran-align, github.com/cpfair/quran-align | Data CC BY 4.0, kode MIT; 12 qari EveryAyah | Dipakai per qari sebagai unduhan opsional, atribusi Collin Fair |
| Audio murottal | EveryAyah per ayat, Islamic Network CDN | Tidak ada lisensi terbuka untuk membundel rekaman qari terkenal | Streaming per ayat + unduh offline per surah/juz atas permintaan pengguna, atribusi sumber, tidak dibundel dan tidak di-mirror ke repo |
| Pencarian | FTS5 SQLite dibangun di perangkat dari teks lokal | Punya sendiri | Dibangun saat pertama jalan, bukan bundel 24 MB |
| Ikon, ornamen, ilustrasi, SFX, warna | Buatan sendiri, `docs/design/assets/` | Open source project ini | SVG garis, ornamen vektor, SFX sintesis |
| Model tasmi' | sherpa-onnx + quran-asr-tiny | MIT | Diunduh saat pertama tasmi', checksum, lalu offline |
| Model fase lanjut | zipformer arabic fonem / Muaalem | Non-profit / QML, mengikat | Boleh dipertimbangkan karena full free tanpa iklan; putuskan sesudah spike |

## 3. Susunan database Muroqib (skema sendiri)

Dua database terpisah, meniru pola pemisahan referensi tanpa menyalin skemanya:

### quran.db — baca-saja, dibundel ramping (target di bawah 15 MB)
- `surah(id, nama_arab, nama_latin, arti, jumlah_ayat, golongan, halaman_awal)`
- `ayat(id, surah_id, nomor, teks_utsmani, teks_polos, juz, hizb, halaman, penanda_sajdah)`
  - `teks_utsmani` verbatim Tanzil, tidak diubah.
  - `teks_polos` hasil normalisasi sendiri untuk pencarian dan pencocokan tasmi' (bukan mengubah teks tampil).
- `kata(id, ayat_id, urutan_di_ayat, urutan_global, teks, teks_polos, halaman, baris)`
  - ±77 ribu baris kata + penanda akhir ayat, pola per kata seperti referensi, dibangun dari QUL/Tanzil.
- `layout_baris(halaman, baris, kata_awal_id, kata_akhir_id, jenis)` — layout mushaf 604 halaman dari QUL, satu gaya dulu.
- `terjemahan(ayat_id, sumber, teks)` — Indonesia Kemenag sesudah konfirmasi lisensi.
- `tafsir(ayat_id, sumber, jenis, teks)` — wajiz dibundel, tahlili unduhan opsional.
- `qari(id, nama, sumber_audio, pola_url, bitrate)` — metadata saja, audio tidak dibundel.
- Indeks: `kata(ayat_id, urutan_di_ayat)`, `ayat(surah_id, nomor)`, `kata(halaman, baris)`.
- FTS5 `cari_ayat` dibangun di perangkat dari `teks_polos` + terjemahan.

### muroqib.db — milik pengguna, lokal penuh, tanpa akun
- `posisi_bacaan(halaman, ayat_id, diperbarui_pada)` — pembatas lembaran terakhir.
- `penanda(id, ayat_id, catatan, dibuat_pada)`
- `sesi_setoran(id, mulai_pada, selesai_pada, ayat_awal_id, ayat_akhir_id, mode)`
- `kesalahan(id, sesi_id, kata_id, jenis, catatan)` — jenis: terlewat, tambahan, tasykil, ragu.
- `kekuatan_hafalan(ayat_id, skor, terakhir_setoran, jatuh_tempo)`
- `jadwal_murajaah(id, ayat_id, jatuh_tempo, alasan, selesai_pada)` — alasan ditampilkan ke pengguna.
- `target_hafalan(id, rentang, tenggat, progres)`
- `unduhan(id, jenis, kunci, ukuran, checksum, status)` — model AI, audio, font gaya lain, timing qari.
- `pengaturan(kunci, nilai)`

### timing per qari — unduhan opsional, bukan bundel
- `timing_kata(qari_id, ayat_id, kata_mulai, kata_selesai, mulai_ms, selesai_ms)` dibangun dari quran-align CC BY 4.0, format biner/SQLite ramping per qari, bukan JSON 15 qari sekaligus.

## 4. Pipeline membangun data (di lime, bukan di aplikasi)
1. Unduh sumber resmi: Tanzil Uthmani 1.1, resource QUL (per kata + layout), timing quran-align per qari terpilih.
2. Verifikasi checksum sumber, simpan catatan versi dan lisensi tiap resource.
3. Bangun `quran.db` dengan skema di atas; uji hitungan: 114 surah, 6.236 ayat, kata dan layout 604 halaman cocok sumber.
4. Uji teks tampil sama persis dengan Tanzil verbatim (checksum per ayat).
5. Kompres dan ukur ukuran bundel; target APK awal ringan, sisanya unduhan opsional.
6. Tulis atribusi lengkap di aplikasi dan repo: Tanzil, QUL, DigitalKhatt/Amiri, quran-align, EveryAyah/Islamic Network, Kemenag/LPMQ sesudah konfirmasi.

## 5. Yang sengaja tidak dilakukan
- Tidak menyalin database, font, aset, atau isi APK referensi.
- Tidak membundel audio qari, 604 font halaman, timing semua qari, atau indeks FTS jadi.
- Tidak memakai dataset terjemahan/tafsir komunitas untuk rilis tanpa izin penerbitnya.
- Tidak ada akun, paywall, iklan, atau pengiriman rekaman suara ke server.
