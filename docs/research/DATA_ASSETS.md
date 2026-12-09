# Riset Data & Aset — Muroqib

Tanggal riset: 9 Desember 2026. Dokumen ini memetakan sumber data dan aset untuk aplikasi Android Muroqib (`com.muroqib.ai`): teks Al-Qur'an, tampilan mushaf per halaman, terjemahan + tafsir Bahasa Indonesia, audio murottal, dan aset pendukung UI. Fokus penilaian: ketepatan sumber, lisensi/izin pakai, ukuran, dan cara integrasi (bundel di APK vs unduh saat pertama jalan / streaming).

Prinsip umum yang dipakai di rekomendasi bawah:

- **Bundel di APK** hanya yang kecil dan lisensinya jelas: teks Arab, metadata, terjemahan, font. Total target di bawah ±10 MB.
- **Unduh saat pertama jalan / per kebutuhan**: paket mushaf per halaman (font QCF), tafsir lengkap, audio per surah/juz. Audio tidak pernah dibundel utuh.
- Aset yang lisensinya tidak jelas ditandai **RISIKO** dan tidak direkomendasikan untuk dibundel; streaming dari sumber aslinya lebih aman daripada menyalin file-nya.

---

## 1. Teks Al-Qur'an

### 1.1 Tanzil Project (rekomendasi utama untuk teks Arab)

- URL: https://tanzil.net/download/ dan metadata https://tanzil.net/docs/quran_metadata
- Isi: teks Uthmani (sesuai Mushaf Madinah) dan Imlaei (ejaan sederhana), versi Uthmani 1.1. Format TXT, XML, SQL. Ada varian `uthmani-min` (tanda baca minimal) yang berguna untuk pencocokan teks pada fitur tasmi'.
- Metadata terpisah: nama surah, jumlah ayat, tempat turun, penanda juz/hizb, dan 604 halaman mushaf Madinah.
- Lisensi: **Creative Commons Attribution 3.0**. Syaratnya: salinan harus verbatim (mengubah teks tidak diperbolehkan), sumber Tanzil.net harus dicantumkan jelas dengan tautan, dan pemberitahuan hak cipta harus ikut disertakan.
- Ukuran perkiraan: teks Uthmani ±1–2 MB (TXT/XML), metadata < 1 MB. Sangat layak dibundel.
- Integrasi: unduh sekali saat pengembangan, konversi ke SQLite lokal, bundel di APK. Cantumkan atribusi Tanzil di layar "Sumber data & lisensi" dan simpan berkas pemberitahuan di repo. Untuk kebutuhan tasmi' (normalisasi teks untuk perbandingan ASR), simpan teks asli apa adanya di DB dan buat kolom turunan hasil normalisasi secara terpisah, jangan mengubah teks sumbernya.

### 1.2 Quranic Universal Library — QUL (Tarteel) (rekomendasi utama untuk layout mushaf & data kata)

- URL: https://qul.tarteel.ai
- Isi: teks per ayat dan per kata (QPC Hafs dari KFGQPC), layout mushaf berbagai cetakan (termasuk Madinah 604 halaman, 15 baris), metadata juz/hizb/rub'/sajdah/ruku'/manzil, nama surah, font, terjemahan, tafsir, dan data audio beserta segmen waktunya. Ekspor tersedia dalam format SQLite/JSON.
- Lisensi: **campuran per sumber daya**. QUL sendiri menyatakan data boleh dipakai termasuk komersial, tetapi tunduk pada ketentuan tiap sumber daya; banyak halaman sumber daya di QUL tidak mencantumkan info hak cipta ("We don't have copyright information for this resource"). Jadi QUL aman dipakai sebagai sumber layout/metadata, tetapi tiap berkas yang diambil harus dicatat asal-usulnya dan dicek ketentuan aslinya (mis. font KFGQPC tetap tunduk lisensi KFGQPC).
- Ukuran perkiraan: DB layout + kata ±10–50 MB tergantung paket yang diambil (paket render mushaf Madani lengkap dengan 604 font halaman ±46 MB). Ambil subset yang dibutuhkan saja.
- Integrasi: jadikan sumber data layout halaman dan data per kata untuk penandaan ayat saat tasmi'/murottal. Ekstrak tabel yang perlu (halaman → baris → rentang kata) ke DB lokal sendiri; jangan bundel DB QUL utuh tanpa memilah.

### 1.3 AlQuran Cloud / Islamic Network

- URL: https://alquran.cloud/api — API JSON gratis tanpa kunci, edisi teks `quran-uthmani`, terjemahan termasuk `id.indonesian` (Kementerian Agama), dan audio.
- Lisensi: API-nya bebas dipakai; ketentuan Islamic Network menyebut rekaman dilisensikan kepada mereka oleh qari/ahli warisnya untuk redistribusi gratis **non-komersial** pada bitrate yang mereka terbitkan. Terjemahan yang disalurkan lewat Tanzil tunduk ketentuan Tanzil: non-komersial dan wajib atribusi, penggunaan komersial butuh izin penerjemah/penerbit.
- Ukuran: respons JSON per edisi ±2–5 MB.
- Integrasi: bagus sebagai cadangan dan untuk prototipe cepat, tetapi untuk rilis lebih baik data dibundel dari sumber primer (Tanzil/Kemenag) agar aplikasi jalan offline dan tidak tergantung API pihak ketiga. Jangan jadikan API ini ketergantungan runtime utama.

### 1.4 API Qur'an Kemenag (LPMQ) (rekomendasi utama untuk teks + terjemahan + tafsir resmi Indonesia)

- URL: https://quran-api.kemenag.go.id — layanan resmi Lajnah Pentashihan Mushaf Al-Qur'an (LPMQ) Kementerian Agama RI, diluncurkan sebagai "jembatan digital" agar pengembang mengakses teks, terjemahan, dan tafsir resmi Mushaf Standar Indonesia (MSI) dalam format JSON. Pengguna terdaftar sudah lebih dari 1.000 (per rilis Kemenag, Oktober 2025). Sumber: https://kemenag.go.id/nasional/ada-api-qur-an-kemenag-akses-mushaf-standar-indonesia-makin-mudah-BXlpk
- Isi: teks Arab, kitabah, transliterasi, terjemahan Indonesia, catatan kaki, dan tafsir Kemenag (wajiz/ringkas, tahlili, kosakata, munasabah, sabab nuzul).
- Lisensi: **perlu konfirmasi tertulis**. API ini memang disediakan untuk pengembang, tetapi ketentuan pakai resminya (termasuk boleh tidaknya membundel data ke dalam APK dan pemakaian komersial) harus dibaca saat registrasi dan, bila perlu, ditanyakan ke LPMQ. Tandai sebagai **RISIKO sampai ketentuan tertulisnya dibaca**.
- Integrasi: daftar akun pengembang, ambil data sekali saat pengembangan (dengan izin sesuai ketentuan), simpan ke DB lokal, bundel. Ini jalur paling sah untuk konten Indonesia resmi. Alternatifnya, aplikasi mengambil dari API saat pertama jalan lalu meng-cache lokal, bila ketentuan melarang bundel.

### 1.5 Quran.com / Quran Foundation API

- URL: https://api.quran.com/api/v4/
- Isi: metadata surah, teks Uthmani, terjemahan, tafsir, audio per surah beserta segmen waktu per kata.
- Lisensi: **ketat**. Ketentuan pengembang Quran Foundation melarang konten dibundel ke dalam aplikasi tanpa lisensi tertulis; cache dibatasi (sekitar satu minggu) kecuali memakai mekanisme sinkronisasi mereka; dataset butuh lisensi komersial tertulis.
- Integrasi: **tidak direkomendasikan** sebagai sumber data bundel. Boleh jadi referensi pembanding saja.

### Ringkasan teks

| Sumber | Isi | Lisensi | Ukuran | Keputusan |
|---|---|---|---|---|
| Tanzil | Uthmani/Imlaei + metadata 604 halaman | CC BY 3.0, verbatim + atribusi | ±1–2 MB | **Utama** (teks Arab bundel) |
| QUL (Tarteel) | Layout mushaf, data per kata, metadata | Campuran per sumber daya | ±10–50 MB subset | **Utama** (layout & kata) |
| API Kemenag | Teks MSI, terjemahan, tafsir resmi | Perlu konfirmasi tertulis | JSON, beberapa MB | **Utama** (konten Indonesia, setelah izin jelas) |
| AlQuran Cloud | Teks, terjemahan, audio via API | Non-komersial untuk audio/terjemahan | ±2–5 MB per edisi | Cadangan / prototipe |
| Quran.com API | Lengkap + segmen kata | Dilarang bundel tanpa lisensi | — | Hindari untuk bundel |

---

## 2. Tampilan mushaf per halaman

Kebutuhan Muroqib: halaman seperti mushaf cetak (604 halaman Madinah), ayat yang sedang dibaca/disetorkan bisa ditandai, dan posisi halaman mengikuti bacaan. Syarat penandaan per ayat/kata membuat pendekatan berbasis teks jauh lebih cocok daripada gambar halaman.

### 2.1 Pendekatan render

**A. Teks per halaman dengan data layout (direkomendasikan).**
Data layout dari QUL memetakan tiap halaman → 15 baris → rentang kata/ayat. Teks dirender sebagai teks asli (bukan gambar), sehingga ayat/kata bisa di-highlight, ukuran huruf bisa diskalakan, dan mode gelap mudah dibuat.

- Varian font per halaman QCF (QCF_P001–QCF_P604, satu font per halaman, satu glyph per kata): tampilan paling persis cetakan Madinah. Paket lengkapnya ±46 MB (contoh paket render Madani 1405: 604 font woff2 + layout JSON). Terlalu besar untuk bundel awal; cocok sebagai **paket unduhan opsional** "Mushaf Madinah" saat pertama membuka mode mushaf.
- Varian font Unicode tunggal (KFGQPC Hafs / DigitalKhatt / Amiri Quran) + data layout baris: ukuran kecil (< 1 MB font), highlight per ayat mudah, tetapi justifikasi baris tidak akan sepersis cetakan (huruf tidak direnggangkan seperti kaligrafi cetak). Cukup untuk MVP dan mode baca per ayat.

**B. Gambar halaman (tidak direkomendasikan).**
Pindaian 604 halaman mushaf: ukuran besar (ratusan MB pada resolusi layak), tidak bisa highlight ayat, tidak bisa diskalakan bersih, dan lisensi gambar pindaian mushaf cetakan tertentu umumnya tidak jelas. **RISIKO lisensi** dan kalah fungsi. Lewati.

### 2.2 Font Arab

| Font | URL | Lisensi | Ukuran | Catatan |
|---|---|---|---|---|
| KFGQPC HAFS Uthmanic Script | https://qurancomplex.gov.sa/quran-dev (via QUL: https://qul.tarteel.ai/resources/font) | Lisensi KFGQPC: gratis dipakai, disalin, didistribusikan **tanpa modifikasi**; tidak boleh dijual/diubah | ±240–290 KB | Paling otentik untuk teks Uthmani. Bukan lisensi open-source; bundel apa adanya + sertakan teks lisensinya. Jangan subset/konversi. |
| DigitalKhatt Madina (New Madina) | https://github.com/DigitalKhatt | **SIL OFL 1.1** (font), kode layout MIT | < 1 MB | Font parametrik meniru mushaf Madinah 1421H, lisensi paling bersih. Justifikasi persis halaman butuh mesin layout DigitalKhatt (JS/WASM); di Android perlu penyesuaian. Pilihan aman jangka panjang. |
| Amiri Quran | https://github.com/aliftype/amiri | **SIL OFL 1.1** | ±500 KB–1 MB | Naskh klasik, dirancang untuk teks Qur'an, satu bobot. Cocok mode baca per ayat. |
| Scheherazade New | https://software.sil.org/scheherazade/ (juga Google Fonts) | **SIL OFL 1.1** | ±330 KB per bobot | Cakupan tanda baca Qur'ani lengkap, 4 bobot. Cocok teks Arab UI dan mode ayat. |
| Font halaman QCF V1/V2/V4 | via QUL https://qul.tarteel.ai | Lisensi KFGQPC (tanpa modifikasi) | total ±46 MB / 604 halaman | Untuk mode mushaf persis cetakan; jadikan unduhan opsional, bukan bundel. V4 punya pewarnaan tajwid bawaan font. |

Rekomendasi: bundel **KFGQPC Hafs** (teks mushaf) + **Amiri Quran atau Scheherazade New** (mode ayat/UI Arab), semuanya < 2 MB. Paket QCF 604 halaman sebagai unduhan opsional fase berikutnya. Evaluasi DigitalKhatt bila ingin lisensi font sepenuhnya terbuka.

---

## 3. Terjemahan Indonesia + tafsir Indonesia

### 3.1 Terjemahan + tafsir Kemenag (rekomendasi utama)

- Sumber resmi: API Qur'an Kemenag https://quran-api.kemenag.go.id (lihat 1.4). Berisi terjemahan resmi, catatan kaki, transliterasi, tafsir wajiz (ringkas) dan tahlili (lengkap), kosakata, munasabah, sabab nuzul.
- Ketersediaan terstruktur: JSON per ayat/surah, siap dikonversi ke SQLite.
- Lisensi: perlu konfirmasi tertulis dari LPMQ untuk bundel + komersial (**RISIKO sampai jelas**).
- Ukuran perkiraan: terjemahan saja ±2–3 MB teks; tafsir wajiz ±5–15 MB; tafsir tahlili lengkap bisa puluhan MB. Strategi: bundel terjemahan + tafsir wajiz; tafsir tahlili sebagai unduhan opsional.
- Integrasi: ambil sekali saat pengembangan sesuai izin, simpan lokal, tampilkan per ayat di bawah teks Arab / panel tafsir.

### 3.2 EQuran.id API (cadangan praktis)

- URL: https://equran.id/apidev — API v2 gratis tanpa autentikasi: teks Arab, Latin/transliterasi, terjemahan Indonesia, tafsir per ayat, audio per ayat dan per surah (5 qari, CDN cdn.equran.id), doa, jadwal shalat.
- Sumber data: aplikasi Qur'an Kementerian Agama RI (hasil ambil data/scraping dari sumber Kemenag).
- Lisensi: **tidak dinyatakan jelas** untuk redistribusi/bundel. **RISIKO** bila datanya disalin ke APK; lebih aman dipakai sebagai API runtime/cache atau referensi struktur data.
- Integrasi: cocok untuk prototipe dan pembanding struktur JSON; untuk rilis, ganti dengan data Kemenag resmi.

### 3.3 Repo komunitas quran-api-id (cadangan struktur data)

- URL: https://github.com/renomureza/quran-api-id — kode berlisensi MIT; data JSON gabungan: terjemahan + tafsir Kemenag (panjang & pendek), tafsir Quraish Shihab, Al-Jalalain (dari Tanzil), metadata juz/halaman/manzil/ruku/sajda, audio 6 qari.
- Lisensi: MIT untuk kodenya; **data di dalamnya tetap milik sumber masing-masing** (Kemenag, Tanzil dengan ketentuan non-komersial untuk terjemahan/tafsir, dll). Jangan anggap MIT repo otomatis mengizinkan bundel datanya. **RISIKO** untuk tafsir Quraish Shihab/Al-Jalalain tanpa izin penerbit.
- Integrasi: berguna melihat skema JSON yang sudah rapi; ambil datanya hanya setelah izin sumber aslinya jelas.

### 3.4 Tanzil translations

- URL: https://tanzil.net/trans/ — terjemahan berbagai bahasa termasuk Indonesia (Kemenag) dalam format teks per ayat.
- Lisensi: ketentuan Tanzil untuk terjemahan: **non-komersial**, wajib menyebut penerjemah dan sumber Tanzil.net; komersial butuh izin penerjemah/penerbit.
- Integrasi: cadangan bila jalur Kemenag langsung belum beres, dengan catatan batas non-komersial.

Rekomendasi: jalur resmi Kemenag untuk terjemahan + tafsir wajiz (bundel), tahlili unduhan opsional. EQuran.id untuk prototipe. Hindari membundel tafsir Quraish Shihab/Jalalain dari repo komunitas tanpa izin.

---

## 4. Audio murottal

Temuan penting: **tidak ada sumber audio qari terkenal yang memberi lisensi terbuka untuk membundel rekamannya** ke dalam aplikasi/repo. Pola yang aman dan umum: streaming dari CDN sumbernya + cache unduhan per surah/juz atas permintaan pengguna, dengan atribusi qari dan sumber, untuk pemakaian non-komersial. Bila Muroqib kelak berbayar/komersial, izin audio harus diurus tersendiri.

Ukuran acuan per qari (seluruh Al-Qur'an, per ayat): 64 kbps ±700 MB, 128 kbps ±1,4 GB, 192 kbps ±2 GB. Karena itu audio tidak dibundel; strategi: streaming per ayat saat diputar, tombol "unduh surah/juz ini" untuk offline, cache LRU dengan batas ukuran yang bisa diatur pengguna.

### 4.1 EveryAyah (rekomendasi utama per ayat)

- URL: https://everyayah.com — pola berkas `https://everyayah.com/data/{folder}/{SSS}{AAA}.mp3` (surah dan ayat 3 digit). ±79 folder rekaman, ±47 rekaman Arab berbeda (mayoritas Hafs, 3 Warsh), bitrate 16–192 kbps. Qari populer: Mishary Alafasy, Abdul Basit, Husary, Minshawi, Sudais, Shuraim, Maher Al-Muaiqly, dll.
- Lisensi: **tidak ada ketentuan lisensi yang diterbitkan**; hanya disclaimer lama untuk berkas timing yang meminta tautan balik. Rekaman disajikan bebas bertahun-tahun dan banyak dimirror, tetapi tidak pernah dilisensikan formal. **RISIKO bila dibundel/didistribusikan ulang**; streaming + cache per permintaan pengguna + atribusi + tautan balik adalah pola pemakaian yang lazim.
- Kelebihan: per ayat persis kebutuhan highlight ayat dan pengulangan rentang hafalan; HTTPS dan range request didukung.
- Data timing kata: cpfair/quran-align memberi timing per kata untuk 12 rekaman EveryAyah dengan lisensi data **CC BY 4.0** — berguna untuk highlight per kata saat murottal/tasmi'.

### 4.2 Islamic Network CDN / AlQuran Cloud (cadangan utama)

- URL: https://alquran.cloud/api — pola `https://cdn.islamic.network/quran/audio/{bitrate}/{edition}/{nomorAyatGlobal}.mp3` dan `.../audio-surah/{bitrate}/{edition}/{surah}.mp3`. ±190 edisi audio (176 Arab), bitrate 32–192 kbps. Qari antara lain Alafasy (`ar.alafasy`), Husary, Minshawi, Sudais, dll.
- Lisensi: ketentuan mereka menyatakan rekaman dilisensikan qari/ahli warisnya untuk **redistribusi gratis non-komersial** pada bitrate yang diterbitkan. Ini rumusan izin paling jelas di antara sumber audio, tetap non-komersial.
- Integrasi: streaming per ayat/per surah; penomoran ayat global 1–6236 perlu tabel pemetaan surah:ayat → nomor global (mudah dari metadata).

### 4.3 QuranicAudio (per surah)

- URL: https://quranicaudio.com — unduhan `https://download.quranicaudio.com/quran/{path}/{001..114}.mp3`, ±181 qari, per surah.
- Lisensi: halaman about-nya menyatakan boleh diunduh dan dipakai untuk keperluan pribadi gratis; **tidak boleh komersial**. **RISIKO untuk bundel**.
- Integrasi: cocok mode dengar per surah streaming; tidak ada per ayat, jadi kurang cocok untuk highlight/pengulangan ayat tanpa data timing tambahan.

### 4.4 MP3Quran (per surah, pilihan qari terbanyak)

- URL: https://mp3quran.net — API v3 daftar qari/mushaf/riwayat (242 qari, 288 mushaf, 19 riwayat), berkas per surah, dan `ayat_timing` untuk 115 rekaman.
- Lisensi: tidak ditemukan ketentuan lisensi. **RISIKO bila dibundel**; streaming dengan atribusi.
- Integrasi: cadangan bila butuh variasi qari/riwayat per surah.

### 4.5 EQuran.id CDN (per ayat + per surah, 5 qari)

- URL: https://equran.id/apidev — audio per ayat `cdn.equran.id/audio-partial/{qari}/{SSSAAA}.mp3` dan per surah `cdn.equran.id/audio-full/{qari}/{SSS}.mp3`; qari: Abdullah Al-Juhany, Abdul Muhsin Al-Qasim, Abdurrahman as-Sudais, Ibrahim Al-Dossari, Misyari Rasyid Al-Afasi.
- Lisensi: tidak dinyatakan. **RISIKO bila dibundel**.
- Integrasi: praktis untuk pengguna Indonesia dan prototipe; untuk rilis pertimbangkan EveryAyah/Islamic Network yang ketentuannya lebih terbaca.

### Strategi audio yang direkomendasikan

1. Default qari: Mishary Alafasy 64 kbps per ayat (EveryAyah) — jelas, tempo sedang, cocok hafalan.
2. Streaming per ayat dengan prefetch ayat berikutnya; highlight ayat aktif dari urutan putar (tidak butuh timing).
3. Unduh offline per surah/juz atas permintaan; tampilkan ukuran sebelum unduh; cache bisa dihapus per qari.
4. Pilihan qari tambahan diunduh metadatanya saja (daftar folder/edition), audionya tetap streaming.
5. Cantumkan atribusi qari + sumber di layar lisensi; siapkan jalur izin bila aplikasi menjadi komersial.

---

## 5. Aset pendukung UI

### 5.1 Ikon

| Set ikon | URL | Lisensi | Catatan |
|---|---|---|---|
| Material Symbols (Google) | https://fonts.google.com/icons | **Apache 2.0** | Paling native untuk Android, ada ikon masjid, buku, mic, play, bookmark. Ambil SVG/vector drawable seperlunya saja, jangan bundel font ikon utuh. |
| Lucide | https://lucide.dev | **ISC** (sebagian turunan Feather: MIT) | Outline bersih, ±2.000 ikon. Sertakan berkas lisensinya. |
| Tabler Icons | https://tabler.io/icons | **MIT** | Set outline besar, ada varian filled. |

Rekomendasi: Material Symbols untuk konsistensi Android; konversi ikon terpilih menjadi vector drawable XML di `res/drawable`. Ukuran nyaris nol.

### 5.2 Ilustrasi & pattern Islami

- Sumber stok "gratis" (Freepik, Flaticon, dll) umumnya mewajibkan atribusi dan membatasi redistribusi; **RISIKO** dan sering tidak konsisten gayanya. Hindari untuk aset inti.
- Pendekatan aman: buat sendiri pattern geometris Islami sebagai vector drawable / gambar prosedural (bintang delapan, girih sederhana) — bebas lisensi, ringan, bisa diwarnai mengikuti tema. Ornamen kepala surah bisa digambar sebagai bingkai vektor sederhana, bukan menyalin ornamen mushaf cetakan tertentu.
- Bila butuh ilustrasi: unDraw (https://undraw.co, lisensi bebas pakai tanpa atribusi) untuk ilustrasi umum non-Islami; sesuaikan warna brand. Periksa kembali ketentuan saat mengambil.

### 5.3 Font UI Latin

- Inter / Plus Jakarta Sans (OFL 1.1) untuk UI Bahasa Indonesia. Plus Jakarta Sans terasa lokal dan bersih. Bundel 2–3 bobot saja (±300–600 KB).

---

## 6. Rekomendasi akhir & rencana integrasi

### Bundel di APK (fase awal, target < 15 MB data)

1. Teks Uthmani Tanzil (verbatim + atribusi) + metadata surah/juz/halaman → SQLite.
2. Data layout halaman dari QUL (halaman → baris → rentang ayat/kata), diekstrak seperlunya.
3. Terjemahan Indonesia Kemenag + tafsir wajiz (setelah izin tertulis jelas).
4. Font: KFGQPC Hafs + Amiri Quran/Scheherazade New + Plus Jakarta Sans.
5. Ikon Material Symbols terpilih sebagai vector drawable; pattern geometris buatan sendiri.

### Unduh saat pertama jalan / atas permintaan

1. Paket mushaf QCF 604 halaman (±46 MB) untuk tampilan persis cetakan Madinah.
2. Tafsir tahlili Kemenag lengkap.
3. Audio per surah/juz per qari pilihan (streaming default, unduh untuk offline).

### Risiko lisensi yang harus dibereskan sebelum rilis publik

1. **API Kemenag**: baca ketentuan registrasi; konfirmasi boleh bundel + komersial atau tidak. Bila tidak boleh bundel, ambil data saat pertama jalan dan cache lokal.
2. **Audio**: semua sumber non-komersial/tidak jelas. Aman untuk aplikasi gratis dengan streaming + atribusi; aplikasi berbayar butuh izin qari/penerbit.
3. **QUL**: catat asal tiap sumber daya yang diambil; font/layout KFGQPC tunduk lisensi KFGQPC (tanpa modifikasi, tanpa jual).
4. **Quran.com**: jangan bundel kontennya tanpa lisensi tertulis.
5. **Tafsir selain Kemenag** (Quraish Shihab, Jalalain dari repo komunitas): jangan bundel tanpa izin penerbit.

### Sampel

Tidak ada aset yang diunduh pada riset ini; folder `samples/` disiapkan kosong. Sampel kecil berlisensi jelas (mis. font OFL, potongan teks Tanzil) bisa ditambahkan pada fase implementasi dengan catatan asal-usulnya di folder tersebut.

## Sumber

- Tanzil — unduhan teks & ketentuan: https://tanzil.net/download/ ; metadata: https://tanzil.net/docs/quran_metadata ; terjemahan: https://tanzil.net/trans/
- Quranic Universal Library (Tarteel): https://qul.tarteel.ai
- API Qur'an Kemenag (LPMQ): https://quran-api.kemenag.go.id ; rilis resmi: https://kemenag.go.id/nasional/ada-api-qur-an-kemenag-akses-mushaf-standar-indonesia-makin-mudah-BXlpk
- AlQuran Cloud / Islamic Network: https://alquran.cloud/api
- Quran.com API: https://api.quran.com/api/v4/
- EQuran.id: https://equran.id/apidev
- Repo komunitas quran-api-id: https://github.com/renomureza/quran-api-id
- KFGQPC: https://qurancomplex.gov.sa/quran-dev
- DigitalKhatt: https://github.com/DigitalKhatt
- Amiri / Amiri Quran: https://github.com/aliftype/amiri
- Scheherazade New (SIL): https://software.sil.org/scheherazade/
- EveryAyah: https://everyayah.com
- QuranicAudio: https://quranicaudio.com
- MP3Quran: https://mp3quran.net
- Timing kata cpfair/quran-align (CC BY 4.0): https://github.com/cpfair/quran-align
- Material Symbols: https://fonts.google.com/icons ; Lucide: https://lucide.dev ; Tabler Icons: https://tabler.io/icons
- unDraw: https://undraw.co
