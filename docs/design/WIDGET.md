# Widget Layar Utama Muroqib

Referensi punya 26 kelas widget. Muroqib membuat versi orisinal yang lebih sedikit dan jelas gunanya. Semua widget memakai palet `colors.json`, logo dan ikon SVG buatan sendiri, tanpa akun, data dari `muroqib.db` lokal.

## Widget 1 — Pembatas Terakhir (2x2)
- Isi: logo kecil, "Pembatas", surah dan ayat terakhir, halaman, tombol lanjut baca.
- Ketuk: buka Mushaf di posisi terakhir.
- Kosong: "Mulai dari Al-Fatihah".

## Widget 2 — Muraja'ah Hari Ini (4x2)
- Isi: jumlah ayat jatuh tempo hari ini, rentang terdekat, alasan singkat, tombol mulai setoran.
- Ketuk: buka Muraja'ah. Selesai semua: "Hari ini bersih, alhamdulillah".
- Tanpa streak, tanpa hitungan hari beruntun yang menekan.

## Widget 3 — Ayat Pengingat (4x2)
- Isi: satu ayat pilihan pengguna atau ayat target hafalan, teks Arab singkat dan artinya, tombol dengar.
- Ketuk: buka ayat itu di Mushaf. Ganti ayat dari pengaturan widget.

## Widget 4 — Target Hafalan (2x2)
- Isi: cincin progres target, rentang target, sisa ayat.
- Ketuk: buka Beranda bagian target.

## Aturan teknis untuk agen pembuat APK
- Android AppWidget dengan Glance atau RemoteViews, data dibaca dari database lokal, diperbarui saat posisi, jadwal, atau target berubah dan maksimal berkala 30 menit.
- Mode terang krem/hijau dan malam hijau gelap mengikuti tema sistem.
- Tidak ada jaringan, tidak ada akun, tidak ada iklan di widget.
- Ukuran bisa diubah, teks tidak terpotong di 2x2.
- Selesai bila: empat widget terpasang di launcher, datanya sama dengan aplikasi, ketuk membuka halaman yang benar.
