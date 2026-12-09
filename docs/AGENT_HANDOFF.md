# Serah Terima ke Agen Pembuat APK Muroqib

Dokumen ini adalah perintah kerja lengkap untuk agen yang mengembangkan aplikasi Muroqib. Kerjakan fase berurutan, satu per satu sampai selesai. Jangan melompat, jangan mengarang keputusan yang sudah terkunci, dan verifikasi tiap fase sebelum lanjut.

## Baca dulu, berurutan
1. `README.md` — konsep.
2. `docs/README.md` — indeks dan keputusan pemilik.
3. `docs/prd/PRD.md`, `docs/prd/ARCHITECTURE.md`, `docs/prd/DATA_MODEL.md` — kebutuhan, arsitektur awal, model data.
4. `docs/design/UI_UX.md` — UI/UX orisinal, wajib diikuti, jangan meniru aplikasi referensi.
5. `docs/design/ARCHITECTURE_FLUTTER.md` — foldering OOP Flutter.
6. `docs/design/assets/README.md` + `colors.json` + `svg/` — palet dan aset buatan sendiri, pakai ini.
7. `docs/data/DATABASE_BLUEPRINT.md` — susunan database, sumber gratis, lisensi, pipeline data.
8. `docs/research/AI_TASMI_MODEL.md` — model tasmi' dan strategi pencocokan.
9. `docs/research/DATA_ASSETS.md` — sumber data/aset dan lisensinya.
10. `docs/analysis/deep-00-index.md` sampai `deep-03` — hasil REA referensi, hanya pola fungsional dan inventaris. Dilarang menyalin kode, aset, database, font, teks UI, atau susunan layar referensi.

## Keputusan terkunci, jangan diubah
- Flutter, package `com.muroqib.ai`, Android dulu.
- Full free, tanpa langganan, tanpa paywall, tanpa iklan, open source. Repo publik FAHMYZAR/muroqib.
- Model AI tasmi' diunduh saat pertama masuk fitur tasmi', progres + checksum, sesudah itu offline penuh. Gagal unduh tidak mengunci fitur lain.
- UI/UX orisinal nuansa majelis/mushaf kertas, istilah Indonesia: Beranda, Mushaf, Setoran, Muraja'ah, Catatan Semakan, Pembatas.
- Aset: pakai `docs/design/assets/`; yang belum ada dibuat sendiri (SVG, ornamen, ilustrasi vektor, SFX sintesis). Dilarang memakai aset aplikasi referensi.
- Data: teks Tanzil verbatim + atribusi, layout/per kata QUL dengan cek lisensi per resource, font mushaf teks OFL satu gaya dibundel, terjemahan/tafsir Kemenag sesudah konfirmasi lisensi/tashih LPMQ, timing quran-align CC BY 4.0 per qari unduhan opsional, audio streaming per ayat + unduh offline atas permintaan, tidak membundel audio qari.
- Tanpa akun di MVP, rekaman suara dan data hafalan lokal, tidak dikirim ke server.
- OOP, foldering per fitur sesuai `ARCHITECTURE_FLUTTER.md`: `app/core/data/domain/features/shared`, satu kelas satu tanggung jawab, domain tidak tahu Flutter, STT di belakang antarmuka.

## Fase kerja dan kriteria selesai

### Fase 0 — Fondasi repo dan toolchain
- Siapkan Flutter + Android SDK di mesin kerja (lime) atau GitHub Actions bila toolchain lokal tidak memungkinkan.
- `.gitignore` lengkap, APK referensi dan file unduhan besar tidak masuk repo.
- Selesai bila: build kosong/debug berhasil dan perintah build tercatat di README.

### Fase 1 — Scaffold Flutter
- Struktur folder persis arsitektur, tema dari `colors.json`, routing empat tab Beranda/Mushaf/Setoran/Muraja'ah, aset SVG terpasang.
- Selesai bila: aplikasi jalan, empat tab bisa dibuka, tema terang/malam sesuai palet, tidak ada aset referensi.

### Fase 2 — Pipeline data dan quran.db
- Ikuti `DATABASE_BLUEPRINT.md`: unduh sumber resmi, verifikasi checksum dan lisensi, bangun `quran.db` ramping target di bawah 15 MB.
- Uji: 114 surah, 6.236 ayat, kata dan layout 604 halaman cocok sumber, teks tampil sama persis Tanzil verbatim.
- Selesai bila: database terbundel, query halaman/ayat/kata terbukti, atribusi tercatat.

### Fase 3 — Mushaf reader
- Per halaman 604 dan gulir ayat, penanda juz/halaman, pembatas posisi terakhir, arti per ayat di margin, font Arab bisa diperbesar, kata bisa disembunyikan.
- Selesai bila: buka halaman mana pun cepat, posisi terakhir kembali sesudah aplikasi ditutup, highlight kata bekerja.

### Fase 4 — Murottal
- Streaming per ayat, unduh offline per surah/juz atas permintaan, highlight kata dari timing qari terpilih, pemutar latar dengan notifikasi jujur.
- Selesai bila: putar ayat dan rentang ayat, offline sesudah unduh, timing cocok qari.

### Fase 5 — Database pengguna dan muraja'ah dasar
- `muroqib.db`: posisi, penanda, sesi, kesalahan, kekuatan hafalan, jadwal muraja'ah beralasan, target, unduhan, pengaturan.
- Selesai bila: data bertahan sesudah restart, migrasi skema teruji.

### Fase 6 — Tasmi' dan setoran AI lokal
- Unduhan model pertama kali, izin mic, foreground service microphone, STT lokal sherpa-onnx + quran-asr-tiny, pencocokan kata berjangkar posisi, status benar/ragu/salah, petunjuk bertahap, berhenti saat salah bisa diatur, hasil masuk Catatan Semakan dan muraja'ah.
- Ukur false alarm dengan rekaman Indonesia termasuk kesalahan disengaja; ambang condong memaafkan.
- Selesai bila: setoran satu halaman penuh offline sesudah model terunduh, kesalahan tercatat per kata, metrik false alarm dilaporkan apa adanya.

### Fase 7 — Muraja'ah dan uji hafalan
- Jadwal beralasan, backlog jujur, kekuatan hafalan, uji rentang acak dengan intip terbatas, onboarding praktik satu ayat.
- Selesai bila: alur setoran -> kesalahan -> muraja'ah -> kekuatan berubah terbukti end-to-end.

### Fase 8 — Aset pelengkap dan poles
- SFX sintesis, ilustrasi vektor orisinal, keadaan kosong/gagal unduh/izin ditolak, aksesibilitas, antislop delivery gate.
- Selesai bila: tidak ada placeholder, kontras dan target sentuh lolos, tidak mirip aplikasi referensi.

### Fase 9 — Rilis open source
- Lisensi project, atribusi lengkap semua sumber data/font/model, README cara build, GitHub Actions build APK, checksum rilis.
- Konfirmasi lisensi/tashih Kemenag sebelum bundel terjemahan/tafsir dirilis.
- Selesai bila: APK rilis terverifikasi terpasang dan jalan di HP nyata, sumber dan lisensi terbuka di repo.

## Aturan kerja
- Repo adalah sumber kebenaran; commit kecil per fase dengan pesan jelas, push, verifikasi remote sesudah push.
- Jangan mengklaim selesai dari build saja: uji di jalur asli, file asli, durasi penuh untuk audio/setoran.
- Jangan menambah fitur berbayar, akun, iklan, leaderboard, atau istilah/branding aplikasi referensi.
- Bila sumber data lisensinya tidak jelas, berhenti di bagian itu, catat, pakai cadangan yang jelas, jangan nekat membundel.
- Laporkan tiap fase: yang dikerjakan, bukti verifikasi, yang belum, risiko berikutnya.
