# Audit Komparasi Terakhir: Referensi vs Muroqib

Perbandingan menyeluruh hasil REA aplikasi referensi melawan docs, aset, dan data Muroqib yang sudah ada di repo. Status jujur per kategori.

| Kategori hasil REA | Padanan Muroqib | Status |
|---|---|---|
| Reader mushaf per halaman 604, layout QPC/IndoPak | Blueprint layout QUL satu gaya, UI/UX mushaf, fase 3 handoff | Rancangan lengkap, database belum dibangun |
| Data per kata 83.668 baris | Skema `kata` + pipeline QUL/Tanzil di blueprint | Rancangan lengkap, belum dibangun |
| Teks Utsmani | Tanzil verbatim CC BY 3.0 + aturan atribusi | Sumber terkunci |
| Font mushaf 626 file 84,84 MB | Satu font teks OFL dibundel, gaya lain unduhan | Keputusan terkunci, file font belum diambil |
| Terjemahan/tafsir banyak bahasa | Indonesia Kemenag/LPMQ | Menunggu konfirmasi lisensi/tashih sebelum bundel rilis |
| Timing audio 15 qari 20,45 MB | quran-align CC BY 4.0 per qari unduhan | Sumber terkunci, belum dibangun |
| Audio murottal CDN per ayat | EveryAyah/Islamic Network streaming + unduh offline | Sumber terkunci |
| Koreksi AI server | Model lokal quran-asr-tiny MIT 18,9 MB sudah di git, unduh dari git + sha256 terverifikasi | Lengkap |
| Mode setoran: lock halaman, resumable, stop saat salah, threshold, tasykil, mutasyabihat | PRD + UI/UX + fase 6 handoff, mutasyabihat dari QUL | Rancangan lengkap |
| Riwayat kesalahan, SRS FSRS, backlog, heatmap, target, streak, achievements | Muraja'ah beralasan, backlog jujur, kekuatan hafalan, target; streak saver dan paywall sengaja tidak ditiru | Rancangan lengkap, pengganti orisinal |
| Spot testing | Uji hafalan nama dan aturan sendiri, tanpa kuota | Rancangan lengkap |
| Onboarding praktik recite | Onboarding praktik satu ayat | Rancangan lengkap |
| Akun, langganan, RevenueCat, iklan | Sengaja tidak ada: full free open source tanpa akun MVP | Keputusan terkunci |
| Analytics, crash, growthbook, intercom | Sengaja tidak ada di MVP demi privasi lokal | Keputusan terkunci |
| Mic foreground service + notifikasi | Fase 6 handoff, notifikasi jujur | Rancangan lengkap |
| Background downloader | Unduhan model/audio/font dengan progres, checksum, batal | Rancangan lengkap |
| Notifikasi pengingat | Muraja'ah jatuh tempo, tanpa streak saver | Rancangan lengkap |
| Widget layar utama 26 kelas | Belum dirancang | Belum, fase lanjut |
| Ikon, ilustrasi, SFX, warna | 17 SVG buatan sendiri termasuk ilustrasi majelis, 5 SFX sintesis, palet colors.json | Lengkap untuk MVP |
| Pencarian FTS5 24,38 MB | FTS5 dibangun di perangkat | Rancangan lengkap |
| Database pengguna lokal | Skema muroqib.db lengkap di blueprint + DATA_MODEL | Rancangan lengkap |
| Native library split ABI | Base split referensi tanpa lib, tidak bisa dibedah | Unknown tercatat, tidak menghalangi |
| Protokol voice server referensi | Tidak dipakai, AI lokal | Tidak relevan |

## Kesimpulan
Yang sudah lengkap dan siap diserahkan: seluruh docs, keputusan, UI/UX, arsitektur, aset, SFX, palet, blueprint database dan sumber gratisnya, model AI di git, dan handoff fase 0 sampai 9.

Yang memang belum ada karena itu pekerjaan agen pembuat APK: kode aplikasi, quran.db hasil pipeline, file font terpilih, timing per qari hasil bangun, dan widget.

Yang menunggu pihak luar: konfirmasi lisensi/tashih terjemahan-tafsir Kemenag ke LPMQ sebelum bundel rilis.

Tidak ada kategori fitur referensi yang belum dipetakan. Yang tidak ditiru adalah keputusan sadar: akun, paywall, iklan, analytics, streak saver, dan koreksi server.
