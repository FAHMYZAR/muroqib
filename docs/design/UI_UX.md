# UI/UX Muroqib — Rancangan Orisinal dari Hasil REA

Prinsip: pola fungsional hasil REA diadopsi, tampilan/susunan/istilah/aset dibuat sendiri. Bukan kloningan Tarteel.

## Identitas
- Nuansa majelis dan mushaf kertas: latar krem hangat, tinta hijau tua dan cokelat, aksen emas tipis. Mode malam tinta di atas hijau gelap.
- Tipografi: Plus Jakarta Sans (OFL) untuk UI, satu font mushaf teks OFL (DigitalKhatt/Amiri) untuk ayat.
- Ornamen, ikon, ilustrasi, SFX: SVG dan sintesis buatan sendiri. Tidak ada aset Tarteel.
- Istilah Indonesia/pesantren: Beranda, Mushaf, Setoran, Muraja'ah, Catatan Semakan, Pembatas.

## Navigasi
Empat tab bawah: Beranda, Mushaf, Setoran, Muraja'ah. Pengaturan dari Beranda. Reader adalah pusat; tab lain kembali ke posisi lembaran terakhir.

## Layar
1. Beranda berbasis pembatas buku: lembaran terakhir, target hari ini, jadwal muraja'ah terdekat, ringkasan catatan semakan. Tanpa streak saver, tanpa paywall, tanpa akun di MVP.
2. Mushaf: satu gaya mushaf, per halaman 604 atau gulir ayat, penanda juz/halaman, arti per ayat bisa dibuka di margin bawah, murottal per ayat dengan highlight kata. Kata bisa disembunyikan per ayat/kata untuk latihan.
3. Setoran (tasmi'): sesi majelis. Pilih rentang ayat, tekan mic, AI lokal mengikuti posisi kata di mushaf, kata benar mengisi, kata ragu kuning, kesalahan dicatat di margin seperti catatan semakan guru, bukan skor akhir. Petunjuk bertahap saat berhenti lama. Berhenti saat salah bisa diatur. Model AI diunduh sekali saat pertama masuk layar ini, dengan progres dan checksum, sesudah itu offline.
4. Hasil setoran: daftar kesalahan per ayat (terlewat, tambahan, tasykil), tombol ulang ayat, masukkan ke muraja'ah.
5. Muraja'ah: jadwal beralasan (kenapa ayat ini muncul hari ini), backlog ditampilkan jujur, bukan heatmap. Selesai muraja'ah memperbarui kekuatan hafalan.
6. Uji hafalan: rentang acak dengan intip terbatas, nama dan aturan sendiri, tanpa kuota berbayar.
7. Onboarding: langsung praktik membaca satu ayat pendek dan melihat koreksi, baru penjelasan singkat. Tanpa akun.

## Aksesibilitas dan rasa
- Target sentuh besar, font Arab bisa diperbesar, kontras cukup, gerak seperlunya.
- Keadaan kosong, gagal unduh model, dan izin mic ditolak dirancang eksplisit dan tenang.
- Tidak ada iklan, tidak ada leaderboard, tidak ada istilah/branding Tarteel.
