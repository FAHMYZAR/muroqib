# Bedah REA Mendalam Tarteel 5.83.7 — Indeks

Dikerjakan di box lime dengan REA 7.0.0 (JADX headless 0.8.0 heap 4 GB, Ghidra 12.2, Hopper demo). APK 190 MB yang di sandbox OOM, di lime semua perintah exit 0 sekitar 21 detik. Clean-room: hanya struktur, flow, skema, dan identifier; tidak ada kode/aset Tarteel yang disalin untuk dipakai ulang. Aset hanya inventaris referensi untuk mencari padanan berlisensi terbuka atau membuat sendiri. UI/UX Muroqib dirancang orisinal, tidak meniru Tarteel.

## Laporan
- deep-01-classes-native.md — 26.392 kelas, 10 dex, kelas aplikasi hanya 32, MicRecordingService hanya penjaga foreground, perekaman di HybridMicStream (Nitro C++), manifest lengkap 26 permission/21 activity/19 service/33 receiver/14 provider, deep link, signing, split.
- deep-02-data-assets.md — assets 1.900 file/169,6 MB, font QCF 604 halaman, tiga SQLite (kata 83.668 baris, layout 604 halaman, timing 15 qari, FTS5), tabel padanan terbuka.
- deep-03-bundle-flow.md — bundle Hermes bytecode v98, endpoint voice/api/CDN, peta flow onboarding/reader/setoran/SRS/spot test, pemisahan pola umum vs khas Tarteel vs arah Muroqib.

## Keterbatasan yang tidak dilewati diam-diam
- Base split tanpa lib/: semua .so (Hermes, Nitro C++, MMKV, Skia) tidak ada, jadi Ghidra/Hopper tidak punya target native di APK ini. Perlu split ABI untuk bedah native.
- Bundle Hermes bytecode: identifier terbaca, logika JS tidak didecompile untuk disalin.
- Protokol persis ke voice server tidak terbaca dari strings, dicatat unknown.

## Pelajaran inti buat Muroqib
1. Fondasi data per kata + layout per baris adalah kunci reader dan koreksi per kata; bangun skema sendiri yang ramping dari Tanzil + QUL.
2. Satu font mushaf teks OFL dibundel, gaya lain unduhan opsional; jangan bundel 604 font halaman.
3. Koreksi lokal di perangkat (model diunduh saat pertama tasmi'), bukan server seperti Tarteel.
4. Timing audio per qari dan FTS dibangun/diunduh seperlunya, bukan dibundel puluhan MB.
5. Mic butuh foreground service type microphone + notifikasi yang jujur; perekaman dipisah dari penjaga service.
6. SRS + backlog + riwayat kesalahan adalah pola fungsional yang diadopsi dengan istilah dan tampilan sendiri.
