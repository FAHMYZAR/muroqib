# PRD — Muroqib

Dokumen kebutuhan produk untuk aplikasi Android **Muroqib** (`com.muroqib.ai`).

Status dokumen: draf awal dari konsep fahmy. Bagian yang ditandai **[menunggu referensi]** akan dilengkapi setelah hasil bedah aplikasi referensi (Tarteel) selesai. Bagian **[usulan]** belum diputuskan fahmy. Bagian **[diputuskan]** adalah arahan fahmy yang sudah tetap.

## 1. Visi

Muroqib adalah aplikasi Al-Qur'an yang tidak berhenti di membaca dan mendengarkan. Aplikasi ini menyemak hafalan pengguna seperti guru: pengguna membaca hafalannya dengan suara, AI di dalam aplikasi mendengarkan, mengikuti posisi ayat di tampilan mushaf, menandai kesalahan secara langsung, lalu mengingat riwayat kesalahan itu untuk menyusun muraja'ah berikutnya.

Satu kalimat: **mushaf, murottal, arti/tafsir, dan penyemak hafalan AI dalam satu aplikasi ringan yang bekerja lokal di perangkat.**

Nama *muroqib* (مراقب) berarti pengawas/penjaga — peran AI penyemak di aplikasi ini.

## 2. Masalah yang diselesaikan

- Penghafal Al-Qur'an sering setoran sendiri tanpa ada yang menyemak, sehingga kesalahan hafalan tidak ketahuan dan terlanjur melekat.
- Aplikasi Al-Qur'an yang ada umumnya hanya untuk membaca/mendengarkan; fitur semak hafalan kalaupun ada biasanya bergantung layanan cloud dan akun.
- Riwayat hafalan (ayat yang sering salah, hafalan yang mulai lemah) jarang tercatat rapi, sehingga muraja'ah dilakukan asal ulang, bukan berdasarkan kelemahan nyata.

## 3. Target pengguna

| Pengguna | Kebutuhan utama |
|---|---|
| Santri / pelajar penghafal | Setoran rutin, tahu ayat yang salah, target hafalan |
| Penghafal mandiri (dewasa) | Muraja'ah terjadwal berdasarkan riwayat, tanpa guru tetap |
| Pembaca umum | Baca mushaf, dengar murottal, lihat arti dan tafsir |
| Pengguna HP kelas menengah ke bawah | Aplikasi ringan, hemat kuota, bisa offline **[diputuskan: ringan]** |

Bahasa antarmuka awal: Bahasa Indonesia **[usulan]**, teks Al-Qur'an bahasa Arab.

## 4. Keputusan yang sudah tetap

- **[diputuskan]** Platform Android, package name `com.muroqib.ai`.
- **[diputuskan]** Stack Kotlin/Java ringan dengan XML Views, bukan Compose yang berat.
- **[diputuskan]** Fitur inti: baca mushaf per halaman, dengar murottal, arti + tafsir, tasmi'/setoran disemak AI di dalam aplikasi, memori + database lokal.
- **[diputuskan]** AI penyemak berjalan lokal di Android (di dalam APK), membandingkan bacaan suara pengguna dengan teks Arab Al-Qur'an secara live, mirip speech-to-text yang mengikuti bacaan.
- **[diputuskan]** Tampilan mushaf menunjukkan posisi bacaan dan sudah sampai lembar/halaman mana.

## 5. Fitur per modul

### 5.1 Modul Baca (Mushaf)

- Mushaf per halaman (lembaran), geser halaman seperti mushaf cetak; nomor halaman dan juz selalu terlihat.
- Navigasi: daftar surah, daftar juz, lompat ke halaman, pencarian ayat **[usulan: pencarian masuk MVP]**.
- Halaman terakhir dibaca tersimpan otomatis; membuka aplikasi kembali ke posisi terakhir (opsional: tombol "lanjutkan bacaan" di beranda).
- Penanda (bookmark) manual per ayat/halaman, bisa diberi catatan **[usulan]**.
- Mode per ayat: daftar ayat satu surah dengan teks Arab besar, untuk yang tidak nyaman mode halaman.
- Pengaturan: ukuran font Arab, mode malam, tampil/sembunyi nomor ayat.

### 5.2 Modul Dengar (Murottal)

- Putar murottal per surah dan per ayat; ayat yang sedang diputar ditandai di mushaf dan halaman ikut bergeser.
- Kontrol: putar/jeda, ayat berikut/sebelumnya, kecepatan putar, pengulangan (satu ayat, rentang ayat, satu surah) dengan jumlah ulangan.
- Putar di latar belakang dengan notifikasi media; tetap jalan saat layar mati.
- Pilihan qari **[menunggu referensi + ketersediaan lisensi audio]**.
- Unduh audio per surah/juz untuk offline; tampilkan ukuran unduhan sebelum mengunduh.

### 5.3 Modul Arti dan Tafsir

- Terjemahan per ayat (Bahasa Indonesia), dibuka dari ayat tanpa meninggalkan halaman.
- Tafsir per ayat dalam panel bawah (bottom sheet) atau halaman tersendiri **[menunggu referensi]**.
- Transliterasi per ayat, bisa dimatikan (default mati **[usulan]**).
- Sumber terjemahan/tafsir harus jelas dan terverifikasi (mis. terjemahan Kemenag) — sumber final **[belum diputuskan]**.

### 5.4 Modul Tasmi' (fitur unggulan)

Tasmi' = pengguna membaca hafalan dengan suara, AI menyemak.

- Pilih rentang: surah, halaman, juz, atau rentang ayat bebas.
- Mode tampilan saat tasmi' **[usulan, menunggu referensi]**:
  - Mode mushaf terbuka: teks terlihat, posisi bacaan ditandai bergerak.
  - Mode hafalan tertutup: teks disembunyikan/diblur, hanya muncul saat pengguna minta petunjuk atau salah. Ini mode yang paling mirip setoran ke guru.
- Selama membaca:
  - AI mengenali bacaan (speech-to-text Arab lokal) dan mencocokkannya kata demi kata dengan teks ayat target.
  - Ayat/kata yang benar ditandai (mis. hijau), yang salah/terlewat ditandai (mis. merah), posisi saat ini ditandai jelas.
  - Halaman mushaf bergeser otomatis mengikuti bacaan; indikator "halaman X dari Y, ayat ke-N" selalu terlihat.
  - Berhenti terlalu lama: aplikasi memberi petunjuk bertahap — awal kata berikutnya, lalu awal ayat — seperti guru yang membisikkan **[usulan ambang waktu dapat diatur]**.
  - Kata tertukar/terlewat: ditandai, pengguna bisa mengulang dari kata itu atau lanjut; keduanya dicatat.
- Selesai sesi: ringkasan hasil — skor kelancaran, daftar ayat yang salah beserta jenis kesalahannya, durasi, dan tombol "ulangi bagian yang salah".
- Hasil sesi tersimpan ke database lokal dan memperbarui peta kekuatan hafalan.

### 5.5 Modul Setoran

Setoran adalah tasmi' yang dicatat sebagai kewajiban/target, bukan latihan bebas:

- Target setoran: rentang hafalan baru per hari/pekan yang ditetapkan pengguna **[usulan]**.
- Sesi setoran memakai mesin tasmi' yang sama, hasilnya ditandai sebagai setoran resmi pada tanggal itu.
- Riwayat setoran: tanggal, rentang, skor, kesalahan — bisa dilihat per pekan/bulan.
- Pengingat setoran harian (notifikasi lokal, tanpa server).

### 5.6 Modul Muraja'ah

- Jadwal muraja'ah disusun dari riwayat: ayat yang sering salah dan hafalan yang lama tidak diulang diprioritaskan.
- Antrean muraja'ah harian: daftar rentang yang disarankan diulang hari ini, satu ketuk langsung masuk mode tasmi'.
- Kekuatan hafalan per surah/halaman ditampilkan sederhana (mis. warna/level), dihitung dari skor dan kebaruan setoran terakhir.
- Algoritma penjadwalan (mis. pengulangan berjarak sederhana) **[usulan, perlu diuji]**.

### 5.7 Modul Progres

- Ringkasan: total hafalan (ayat/halaman/juz), setoran terakhir, rentetan hari (streak) **[usulan]**.
- Peta hafalan: grid halaman/juz dengan warna kekuatan.
- Statistik kesalahan: ayat paling sering salah, jenis kesalahan terbanyak.

### 5.8 Pengaturan dan data

- Pengaturan audio, tampilan, ambang petunjuk tasmi', pengingat.
- Kelola unduhan (audio, data tafsir): lihat ukuran, hapus.
- Ekspor/impor data hafalan lokal **[usulan fase berikutnya]**; tanpa akun, tanpa cloud pada MVP.

## 6. User flow

### 6.1 Baca

1. Buka aplikasi → beranda menampilkan "lanjutkan bacaan halaman X" dan menu modul.
2. Ketuk lanjutkan → mushaf terbuka di halaman terakhir.
3. Geser untuk pindah halaman; ketuk ayat untuk membuka arti/tafsir/putar ayat itu.
4. Keluar → posisi terakhir tersimpan otomatis.

### 6.2 Dengar murottal

1. Dari mushaf atau daftar surah, ketuk tombol putar.
2. Audio berjalan, ayat aktif ditandai, halaman mengikuti.
3. Atur pengulangan/kecepatan dari panel pemutar bila perlu.
4. Matikan layar → audio tetap jalan, kontrol dari notifikasi.

### 6.3 Tasmi'

1. Menu Tasmi' → pilih rentang (surah/halaman/rentang ayat) dan mode tampilan (terbuka/tertutup).
2. Mushaf terbuka di awal rentang; ketuk "Mulai", beri izin mikrofon bila belum.
3. Baca hafalan. Penanda posisi bergerak mengikuti bacaan; kesalahan ditandai saat itu juga; halaman bergeser otomatis.
4. Bila berhenti lama, petunjuk muncul bertahap. Bila salah, ulangi kata/ayat itu atau lanjut.
5. Ketuk "Selesai" (atau rentang habis) → ringkasan hasil tampil.
6. Hasil tersimpan; saran muraja'ah dan peta kekuatan hafalan diperbarui.

### 6.4 Setoran harian

1. Notifikasi/beranda menunjukkan target setoran hari ini.
2. Ketuk target → langsung masuk flow tasmi' dengan rentang target.
3. Selesai → target hari ini ditandai tuntas, masuk riwayat setoran.

### 6.5 Muraja'ah

1. Menu Muraja'ah → antrean hari ini berisi rentang prioritas.
2. Pilih satu rentang → flow tasmi'.
3. Skor baru memperbarui kekuatan hafalan dan jadwal berikutnya.

Flow detail (susunan layar, tombol, transisi) **[menunggu referensi]** hasil bedah Tarteel, lalu disesuaikan dengan konsep fahmy — bukan disalin mentah.

## 7. Kebutuhan fungsional (ringkas)

- FR-1 Mushaf 604 halaman **[usulan: mushaf Madinah standar]** dengan pemetaan halaman–ayat yang akurat.
- FR-2 Navigasi surah/juz/halaman dan pencarian ayat.
- FR-3 Penanda otomatis posisi terakhir + bookmark manual.
- FR-4 Pemutar murottal per ayat/surah dengan penanda ayat aktif, pengulangan, kecepatan, latar belakang.
- FR-5 Terjemahan dan tafsir per ayat dari data lokal.
- FR-6 Tasmi' live: STT Arab lokal, pencocokan kata demi kata, penandaan benar/salah/terlewat, petunjuk bertahap, pergeseran halaman otomatis.
- FR-7 Ringkasan hasil sesi dan penyimpanan riwayat ke database lokal.
- FR-8 Target setoran, riwayat setoran, pengingat lokal.
- FR-9 Antrean muraja'ah berbasis riwayat kesalahan dan kebaruan hafalan.
- FR-10 Progres dan peta kekuatan hafalan.
- FR-11 Unduhan audio/data untuk offline dengan pengelolaan ukuran.

## 8. Kebutuhan non-fungsional

- **Offline-first**: baca, arti/tafsir, riwayat, dan tasmi' (model lokal) bekerja tanpa internet. Internet hanya untuk unduh audio/data tambahan dan unduhan model AI pertama kali.
- **Model AI diunduh saat pertama tasmi'** **[diputuskan fahmy, 9 Desember 2026]**: model tidak dibundel di APK. Saat pengguna pertama membuka tasmi', aplikasi mengunduh model sekali dengan indikator progres dan verifikasi checksum, menyimpannya di penyimpanan lokal, lalu tasmi' berikutnya jalan offline penuh. Gagal unduh tidak boleh mengunci fitur lain.
- **Ringan**: APK dan pemakaian RAM/CPU hemat; target lancar di HP kelas menengah ke bawah. Ukuran unduhan model adalah penentu utama pengalaman pertama tasmi' — perlu batas ukuran yang disepakati **[belum diputuskan]**.
- **Privasi**: rekaman suara dan data hafalan diproses dan disimpan lokal; tidak dikirim ke server. Tanpa akun pada MVP.
- **Akurasi teks**: teks Al-Qur'an, pemetaan halaman, terjemahan, tafsir dari sumber terverifikasi; kesalahan satu huruf pun tidak boleh.
- **Latensi tasmi'**: penandaan posisi/kesalahan terasa langsung saat membaca (target di bawah ~1 detik setelah kata selesai diucapkan **[usulan target]**).
- **Ketahanan sesi**: sesi tasmi' yang terputus (telepon masuk, aplikasi tertutup) tidak menghilangkan hasil yang sudah tercatat.
- **Aksesibilitas dasar**: font Arab dapat diperbesar, kontras cukup, target sentuh besar.

## 9. Prioritas: MVP vs fase berikutnya

### MVP (rilis pertama yang layak dipakai)

1. Mushaf per halaman + navigasi + posisi terakhir.
2. Terjemahan per ayat.
3. Murottal per ayat/surah dengan penanda ayat (satu qari dulu).
4. Tasmi' satu rentang dengan penandaan benar/salah dan ringkasan hasil.
5. Database lokal: riwayat sesi, kesalahan per ayat.
6. Muraja'ah sederhana: daftar ayat sering salah.

### Fase berikutnya

- Mode hafalan tertutup penuh + petunjuk bertahap yang matang.
- Tafsir lengkap, transliterasi, banyak qari.
- Target setoran + pengingat + streak.
- Penjadwalan muraja'ah berjarak yang lebih pintar, peta kekuatan hafalan.
- Ekspor/impor data, sinkronisasi opsional.
- Penilaian tajwid (makhraj, mad, ghunnah) — jauh lebih sulit dari pencocokan kata; jangan dijanjikan di MVP.

Urutan pengerjaan kasar mengikuti README repo: fondasi + mushaf → data Quran lokal → murottal → database lokal → tasmi' → memori AI/muraja'ah.

## 10. Metrik keberhasilan

- Pengguna menyelesaikan sesi tasmi' sampai ringkasan (bukan berhenti di tengah karena aplikasi lambat/salah tandai).
- Kesalahan penandaan palsu rendah: bacaan benar yang ditandai salah adalah kegagalan terburuk bagi kepercayaan pengguna. Ukur lewat sesi uji dengan bacaan yang diketahui benar.
- Pengguna kembali setoran/muraja'ah beberapa hari dalam sepekan.
- Aplikasi tetap ringan: ukuran APK + model, waktu buka mushaf, pemakaian baterai saat tasmi'.

Angka target spesifik **[belum diputuskan]**.

## 11. Risiko

| Risiko | Dampak | Mitigasi awal |
|---|---|---|
| Model STT Arab lokal tidak akurat untuk bacaan tartil/murottal | Penandaan salah, pengguna frustrasi | Riset model khusus bacaan Al-Qur'an; uji dengan rekaman nyata; toleransi pencocokan (abaikan perbedaan harakat/tashkeel) |
| Model terlalu besar/lambat di HP kelas bawah | APK besar, tasmi' lag, baterai boros | Batas ukuran model sejak awal; model terkuantisasi; uji di perangkat lemah |
| Lisensi audio murottal, teks, terjemahan, tafsir | Tidak boleh didistribusikan | Pakai sumber berlisensi jelas; catat atribusi; verifikasi sebelum rilis |
| Pemetaan halaman mushaf tidak akurat | Posisi ayat/halaman meleset | Data pemetaan dari sumber mushaf standar, uji silang per juz |
| Pengguna menganggap AI pengganti guru sepenuhnya | Kesalahan tajwid tidak terkoreksi | Bahasa aplikasi jujur: AI menyemak kelancaran hafalan, bukan menggantikan talaqqi |

## 12. Pertanyaan terbuka

1. Sumber data teks Al-Qur'an, terjemahan, tafsir, dan audio murottal: pakai apa, lisensinya bagaimana?
2. Model STT Arab lokal: kandidat model, ukuran, akurasi pada bacaan Al-Qur'an, lisensi. (Riset terpisah.)
3. Mode tasmi' default: mushaf terbuka atau tertutup?
4. Batas ukuran APK + model yang diterima fahmy?
5. Minimum Android (minSdk) dan perangkat uji terlemah?
6. Apakah setoran perlu bisa dibagikan ke guru (mis. laporan hasil), atau murni pribadi?
7. **[menunggu referensi]** Flow dan aset apa dari aplikasi referensi yang layak diadaptasi, dan mana yang tidak.
