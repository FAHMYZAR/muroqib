# Dokumen Muroqib

Hasil persiapan awal project (9 Desember 2026), dikerjakan paralel: bedah APK referensi, PRD, riset model AI, dan riset data/aset.

## Isi

- [analysis/01-tarteel-reference.md](analysis/01-tarteel-reference.md) — bedah APK Tarteel 5.83.7 (referensi flow) memakai REA: stack, inventaris aset, flow fitur, yang relevan diambil dan yang tidak.
- [prd/PRD.md](prd/PRD.md) — kebutuhan produk: fitur per modul, user flow, prioritas MVP, risiko, pertanyaan terbuka.
- [prd/ARCHITECTURE.md](prd/ARCHITECTURE.md) — usulan arsitektur Android Kotlin + XML Views ringan, struktur folder per fitur, alur data tasmi'.
- [prd/DATA_MODEL.md](prd/DATA_MODEL.md) — skema database lokal: data Quran baca-saja terpisah dari data pengguna (setoran, kesalahan, muraja'ah).
- [research/AI_TASMI_MODEL.md](research/AI_TASMI_MODEL.md) — kandidat model STT Arab/Quran ringan yang jalan lokal di Android + strategi pencocokan bacaan.
- [research/DATA_ASSETS.md](research/DATA_ASSETS.md) — sumber teks Quran, font mushaf, terjemahan/tafsir Indonesia, audio murottal, beserta lisensinya.
- [analysis/deep-00-index.md](analysis/deep-00-index.md) — indeks bedah REA mendalam di box lime (kelas/native, data/aset, bundle/flow), clean-room.
- [design/UI_UX.md](design/UI_UX.md) — rancangan UI/UX orisinal Muroqib dari pola fungsional hasil REA, bukan meniru Tarteel.
- [design/ARCHITECTURE_FLUTTER.md](design/ARCHITECTURE_FLUTTER.md) — arsitektur Flutter OOP dengan foldering per fitur.

## Temuan kunci yang mengubah rencana

1. **Tarteel tidak menjalankan AI di perangkat.** Koreksinya streaming ke server dan murottalnya dari CDN. Muroqib yang modelnya lokal di APK adalah keputusan yang berbeda secara sadar: offline dan privat, dengan tantangan akurasi model kecil.
2. **Fondasi Tarteel adalah data Quran per kata** (83.668 baris kata + layout halaman + timing audio per qari). Muroqib butuh fondasi data yang sama jenisnya, dibangun dari sumber terbuka (lihat riset data/aset), bukan disalin dari APK referensi.
3. **Font mushaf per halaman itu besar** (89 MB dari 190 MB APK Tarteel). Muroqib mulai dengan satu gaya mushaf, sisanya unduhan opsional.
4. **Kandidat model MVP:** sherpa-onnx + model Conformer-CTC khusus Quran ±19 MB int8 lisensi MIT. Risiko terbesarnya false alarm (bacaan benar ditandai salah) pada rekaman HP biasa, jadi ambang penilaian harus condong memaafkan dan wajib spike di HP nyata sebelum model dikunci.
5. **Audio murottal tidak dibundel.** Tidak ada sumber qari terkenal berlisensi terbuka untuk bundel; strateginya streaming per ayat + unduh offline per surah/juz atas permintaan.

## Keputusan fahmy

- **Model AI diunduh saat pertama tasmi'** (diputuskan 9 Desember 2026), tidak dibundel di APK. Konsekuensinya: APK awal tetap ringan, unduhan model sekali jalan dengan indikator progres dan verifikasi checksum, sesudah itu tasmi' jalan offline penuh dari penyimpanan lokal. Pengguna yang belum pernah membuka tasmi' tidak menanggung ukuran model.
- **Full free, tanpa langganan, open source** (diputuskan 10 Desember 2026). Tidak ada paywall, tidak ada fitur berbayar, tidak ada iklan. Konsekuensinya: model berlisensi non-profit yang lebih akurat boleh dipertimbangkan untuk fase lanjut, dan semua aset/data harus berlisensi yang cocok dengan distribusi open source atau dibuat sendiri.
- **Flutter, UI/UX orisinal** (10 Desember 2026): hasil REA hanya referensi pola fungsional dan inventaris padanan aset; tampilan, istilah, dan aset Muroqib dibuat sendiri.

## Keputusan yang menunggu fahmy
- Konfirmasi lisensi data terjemahan/tafsir Kemenag ke LPMQ sebelum rilis.
- Scaffold project Android dan urutan implementasi MVP.

APK referensi ada di folder `reference/` di workspace lokal dan tidak ikut masuk repo.
