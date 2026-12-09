# Muroqib

Aplikasi Android untuk membaca, mendengarkan, dan menghafal Al-Qur'an, dengan AI di dalam aplikasi yang menyemak bacaan dan setoran hafalan pengguna.

Nama *muroqib* diambil dari kata Arab مراقب, yang berarti pengawas atau penjaga. Di aplikasi ini, peran itu dipegang AI yang mendengarkan bacaan pengguna, mengikuti posisi ayatnya, dan menandai bagian yang keliru, seperti guru yang menyemak setoran hafalan.

> Status: tahap persiapan. Repo ini baru berisi dokumen konsep. Kode aplikasi belum dibuat.

## Fitur utama

### Baca Al-Qur'an

- Mushaf per halaman, tampilan lembaran seperti mushaf cetak.
- Navigasi per surah, juz, dan halaman.
- Penanda halaman terakhir dibaca, tersimpan otomatis.
- Mode baca per ayat dengan teks Arab yang jelas.

### Dengar murottal

- Audio murottal per surah dan per ayat.
- Ayat yang sedang diputar ditandai di tampilan mushaf.
- Pengulangan ayat atau rentang ayat untuk membantu hafalan.
- Kecepatan putar bisa diatur.

### Arti dan tafsir

- Terjemahan per ayat.
- Tafsir per ayat yang bisa dibuka tanpa meninggalkan halaman bacaan.
- Transliterasi sebagai bantuan baca, bisa dimatikan.

### Tasmi' dan setoran hafalan (fitur unggulan)

Ini inti Muroqib. Pengguna membaca hafalannya dengan suara, lalu AI menyemak:

- Pengguna memilih rentang setoran: surah, halaman, atau rentang ayat.
- Selama setoran, AI mendengarkan dan mengikuti bacaan ayat demi ayat.
- Tampilan mushaf ikut bergerak: halaman terbuka sesuai posisi bacaan, ayat yang sedang dibaca ditandai, dan terlihat sudah sampai lembar mana.
- Kesalahan ditandai langsung: ayat yang terlewat, kata yang tertukar, atau bacaan yang berhenti terlalu lama. Pengguna bisa dibantu dengan petunjuk awal ayat berikutnya, seperti disemak guru.
- Selesai setoran, ada ringkasan hasil: ayat yang lancar, ayat yang salah, dan bagian yang perlu diulang.

### Memori hafalan dan database lokal

- Semua riwayat tersimpan di database lokal di perangkat: setoran, kesalahan per ayat, halaman terakhir, dan target hafalan.
- AI memakai riwayat itu sebagai memori: tahu ayat mana yang sering salah, hafalan mana yang mulai lemah, dan menyarankan muraja'ah pada bagian tersebut.
- Jadwal muraja'ah disusun dari riwayat setoran, bukan sekadar pengingat tetap.
- Data hafalan tetap milik pengguna dan bisa dipakai tanpa akun.

## Gambaran cara kerja tasmi'

1. Pengguna memilih rentang hafalan yang mau disetorkan.
2. Mushaf terbuka di halaman awal rentang tersebut.
3. Pengguna mulai membaca. AI mengenali bacaan dan mencocokkannya dengan teks ayat.
4. Posisi bacaan ditandai bergerak di mushaf. Kalau bacaan menyimpang dari teks, bagian itu ditandai dan pengguna diberi kesempatan mengulang.
5. Di akhir sesi, hasil setoran masuk ke riwayat lokal dan memperbarui peta kekuatan hafalan pengguna.

## Rencana pengembangan

Urutan kasar, belum final:

1. Fondasi aplikasi Android dan tampilan mushaf per halaman.
2. Data Al-Qur'an lokal: teks, terjemahan, tafsir, dan metadata halaman/juz.
3. Pemutar murottal dengan penanda ayat.
4. Database lokal untuk penanda, riwayat, dan target hafalan.
5. Tasmi': pengenalan bacaan, pencocokan ayat, penandaan kesalahan.
6. Memori AI: analisis riwayat kesalahan dan saran muraja'ah.

## Catatan

- Keputusan teknis (framework, sumber data Al-Qur'an, model pengenalan suara) belum dikunci dan akan dicatat di repo ini sebelum implementasi dimulai.
- Ketepatan teks Al-Qur'an, terjemahan, dan tafsir harus berasal dari sumber yang jelas dan terverifikasi.
