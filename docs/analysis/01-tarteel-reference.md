# Analisis Referensi: Tarteel (APK)

Dokumen ini hasil bedah statis APK referensi untuk mengambil **flow, fitur, dan pola arsitektur** yang relevan bagi Muroqib. Clean-room: tidak ada kode hasil decompile yang disalin, tidak ada aset Tarteel yang diekstrak untuk dipakai ulang. Yang dicatat adalah perilaku dan struktur yang teramati dari luar (manifest, inventaris file, skema database, nama modul/kelas, string identifier).

Setiap temuan ditandai **[Observasi]** (langsung terlihat dari bukti) atau **[Inferensi]** (kesimpulan dari observasi).

## 1. Identitas APK

| Hal | Nilai |
|---|---|
| File | `reference/Tarteel.apk`, 190 MB, sha256 `cb2a5ac532e10b8c6aedd2a23379084d3372053acb73d79e4b508316bac9380a` |
| Package | `com.mmmoussa.iqra` |
| Versi | 5.83.7 (versionCode 432) |
| minSdk / targetSdk / compileSdk | 24 / 36 / 36 (Android 7.0 ke atas) |
| Jenis | Base split APK (`requiredSplitTypes=base__abi,base__density`) |
| Activity utama | `com.mmmoussa.iqra.MainActivity` (singleTop, portrait) |

**[Observasi]** Karena ini base split, folder `lib/` kosong: library native (.so per ABI) ada di split terpisah yang tidak ikut terunduh. Jadi inventaris native tidak bisa dinilai dari file ini.

Permission penting **[Observasi]**: `RECORD_AUDIO`, `FOREGROUND_SERVICE_MICROPHONE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, `INTERNET`, `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, billing Play Store. Artinya: merekam mic di foreground service, memutar audio latar, pengingat terjadwal, dan langganan berbayar adalah bagian inti produk.

Service yang menonjol **[Observasi]**:

- `MicRecordingService` — perekaman mic sebagai foreground service.
- `MusicService` (react-native-track-player) — pemutaran murottal latar.
- `ResumableDownloadService` — unduhan audio yang bisa dilanjutkan.
- `AyahADayHeadlessService` — widget ayat harian.

## 2. Metode dan bukti

- `rea inspect-artifact` (summary) — berhasil. Evidence: `docs/analysis/tarteel-artifact-evidence.json`, evidence_id `ev_4075c0538496ff0e992d4678b29baa763338b199aa4cbdd4836611777b08cf61`.
- `rea decode-android-resources --no-strings` dengan apktool 2.10.0 — berhasil, sumber data manifest di atas. Evidence: `docs/analysis/tarteel-resources-evidence.json`, evidence_id `ev_3f27fdb2cfa23d2f7fb985f6ee33effaf7753bdff4f075cca83c3594508b854a`.
- `rea inspect-android-package` dan `search-android-classes` (JADX) — **gagal OOM** di heap 384 MB dan 1024 MB (`Java heap space` saat `load_apk`, resources full). APK 190 MB terlalu besar untuk RAM VM yang tersedia saat analisis (~0,6–1,9 GB). Pengganti yang dipakai: inventaris zip via Python, `strings` pada dex dan bundle Hermes, dan inspeksi skema SQLite (nama tabel/kolom/jumlah baris saja). Ini keterbatasan yang dicatat apa adanya; analisis kelas per kelas lewat JADX belum dilakukan.
- Inventaris file: 3.405 entri, total tak terkompresi 278 MB.

## 3. Stack teknologi

**[Observasi]** Aplikasi ini **React Native**, bukan native Kotlin murni dan bukan Flutter:

- `assets/index.android.bundle` 23,4 MB berupa **bytecode Hermes**.
- `assets/modules.json` memuat 195 modul JS, di antaranya `react-native 0.86.3`, `react 19.2.3`, `metro-runtime 0.84.6`.
- Lapisan native tipis: hanya 76 kelas `com.mmmoussa.iqra.*` teramati di dex, isinya `MainActivity`, `MainApplication`, `MicRecordingService`, `RNPackage`, dan keluarga widget (AyahADay, ModeSelection, Recite, Search, SRS rings). Sisanya 10 file dex (73,9 MB) adalah library.
- Kotlin dipakai di lapisan native (ada `kotlin-tooling-metadata.json`, `.kotlin_builtins`).

Modul JS yang relevan secara arsitektur **[Observasi]**:

| Kebutuhan | Modul teramati |
|---|---|
| Navigasi | `@react-navigation/native`, `react-native-screens`, `react-native-pager-view` |
| State | `@reduxjs/toolkit`, `react-redux`, `redux-persist` |
| Penyimpanan lokal | `react-native-nitro-sqlite`, `react-native-mmkv`, `async-storage` |
| Audio putar | `react-native-track-player`, `react-native-audio-api` |
| Unduhan | `@kesha-antonov/react-native-background-downloader`, `react-native-blob-util` |
| Notifikasi | `@notifee/react-native`, `@react-native-firebase/messaging` |
| Grafis mushaf | `@shopify/react-native-skia`, `react-native-svg`, `react-native-reanimated`, `react-native-gesture-handler`, `react-native-zoom-toolkit` |
| Spaced repetition | `ts-fsrs`, `@open-spaced-repetition/srs-kit` |
| Langganan | `react-native-purchases` (RevenueCat) |
| Akun | `@react-native-google-signin/google-signin`, Apple authentication |
| i18n | `i18next`, `react-i18next`, `react-native-localize` |
| Analitik/error | Sentry, Mixpanel, GrowthBook (feature flag) |

**[Inferensi]** Untuk Muroqib yang direncanakan Kotlin/XML ringan, stack-nya tidak perlu ditiru. Yang ditiru adalah pembagian tanggung jawabnya: UI + state, SQLite lokal, pemutar audio latar, unduhan resumable, notifikasi terjadwal.

## 4. Inventaris aset

| Kategori | Isi | Ukuran |
|---|---|---|
| `assets/fonts/` | 628 file font | 89,0 MB |
| `assets/data/` | 3 database SQLite | 61,8 MB |
| `assets/index.android.bundle` | JS Hermes | 23,4 MB |
| `assets/audio/` | 12 file wav efek suara UI | 2,1 MB |
| `assets/net/` | data kalender Time4J (hijriah dll) | 1,5 MB |
| `res/` | 1.316 file resource Android | 25,2 MB |
| dex (10 file) | kode | 73,9 MB |

Rincian penting:

- **Font mushaf per halaman** **[Observasi]**: 604 file `QCF_P*.ttf` (font halaman mushaf Madinah, satu font per halaman) ditambah `DigitalKhattV2.otf` 5,7 MB, `DigitalKhattIndoPak.otf` 4,8 MB, `DigitalKhattQuranic.otf` 4,2 MB, font KFGQPC Uthmanic dan Nastaleeq, plus Inter untuk UI. Ini penyumbang ukuran terbesar APK.
- **Efek suara** **[Observasi]**: `start.wav`, `end.wav`, `error.wav`, `ding.wav`, `ping.wav`, `pulse.wav`, `hasbuk.wav`, dll. Umpan balik bunyi saat sesi recite mulai/selesai/salah.
- **Tidak ada model ML di APK** **[Observasi]**: tidak ditemukan `.tflite`, `.onnx`, `.pt`, `.gguf`, atau file model sejenis. Tidak ada audio murottal di dalam APK selain efek suara.
- Host yang teramati di bundle **[Observasi]**: `api.tarteel.ai`, `voice-v2.tarteel.io`, `audio-cdn.tarteel.ai` (pola URL per ayat, mis. `.../quran/alafasy/001003.mp3`), `static-cdn.tarteel.ai`, `srs-onboarding.worker.tarteel.ai`.

**[Inferensi]** Pengenalan suara/koreksi AI Tarteel berjalan di **server** (streaming audio ke `voice-v2.tarteel.io`, kemungkinan WebSocket; ada identifier `WebSocketWorker`, `getVoiceServerOption`, `expectedTranscript`/`receivedTranscript`), bukan model lokal di perangkat. Murottal juga streaming/unduh per ayat dari CDN, lalu di-cache lokal dengan timing per ayat. Ini beda mendasar dari rencana Muroqib yang ingin model AI ringan lokal di dalam APK; konsekuensinya dibahas di bagian 7.

## 5. Data Quran lokal (skema teramati)

Tiga SQLite bawaan, hanya skema dan jumlah baris yang dicatat, isinya tidak disalin:

### `quran-data.sqlite` (14,8 MB)

- `words` — 83.668 baris, **satu baris per kata**: `surah_number`, `ayah_number`, `word_number`, `word_number_all`, lalu bentuk kata dalam beberapa mushaf: `uthmani`, `nastaleeq`, `indopak`, `dk_indopak`, `qpc_v1`, `dk_v2`, `dk_v1`, `qpc_hafs`, `is_ayah_marker`.
- `qpc_v1_layout`, `qpc_v2_layout`, `qpc_v4_layout`, `indopak_15_lines_layout` — ±9.046–9.131 baris layout: `page`, `line`, `type`, `is_centered`, `range_start`, `range_end`.

**[Inferensi]** Ini kunci tampilan mushaf dan koreksi per kata: teks disimpan per kata dengan ID global (`word_number_all`), layout halaman memetakan rentang kata ke baris/halaman untuk beberapa riwayat/gaya mushaf (QPC v1/v2/v4, IndoPak 15 baris). Highlight kata yang sedang dibaca/didengar, penandaan kesalahan per kata, dan lompat halaman semuanya bertumpu pada pemetaan kata↔halaman ini.

### `reciter-audio-timing.sqlite` (21,4 MB)

- `ayah_timing` — 93.540 baris: `reciter`, `surah_number`, `ayah_number`, `timings`.

**[Inferensi]** Timing per ayat (kemungkinan juga per kata di dalam kolom `timings`) untuk banyak qari, dipakai menyorot ayat/kata yang sedang diputar dan mode dengar-ikuti.

### `search-data.sqlite` (25,6 MB)

- Indeks FTS: `ayah_index_trigram`, `ayah_index_unicode`, `surah_index` (46.780 baris indeks ayat).

**[Inferensi]** Pencarian ayat/surah offline dengan dua strategi indeks (trigram untuk pencarian sebagian kata, unicode untuk teks Arab).

Terjemahan/tafsir: tidak ada tabel terjemahan di tiga database ini **[Observasi]**; ada identifier `getTranslation`, `Eid-tafsir-saadi`, `Memorizar-tafsir-tabari` di bundle. **[Inferensi]** Terjemahan dan tafsir kemungkinan diunduh per paket bahasa dari CDN dan disimpan lokal setelah diunduh, bukan dibundel semua.

## 6. Flow fitur yang teramati

Dari nama layar/identifier di bundle, service, widget, dan string SRS. Urutan flow adalah rekonstruksi **[Inferensi]** dari potongan observasi, bukan hasil menjalankan aplikasi.

### Onboarding

- Layar: `OnboardingReciteScreen`, `OnboardingCorrectScreen`, `OnboardingProgressScreen`, `OnboardingTutorialBaseComponent`, pertanyaan ambang kesalahan (`...MistakeThresholdQuestionScreen`).
- **[Inferensi]** Pengguna langsung diajak mencoba membaca satu ayat, melihat koreksi AI bekerja, lalu ditanya target/kebiasaan, sebelum masuk beranda. Ada juga onboarding SRS terpisah (`SrsOnboarding`, `srs-onboarding.worker.tarteel.ai`) yang memetakan hafalan yang sudah dimiliki.

### Baca mushaf (reader)

- `reader-mic-fab`, `reader-controls-reciter-picker-toggle`, `reader-nav-search-input`, `switchReaderToRecite`, `ActiveQuranPosition`, `useMushafLayout`, `Mushaf-Heatmap`, `applyTajweedByPage`, `isTajweedColorsEnabled`, `HighlightHiddenWord`, `Mutashabihat` highlight, zoom, pager halaman.
- **[Inferensi]** Reader adalah pusat aplikasi: halaman mushaf bisa digeser, warna tajwid opsional, kata bisa disembunyikan untuk latihan hafalan (hidden words), ayat mutasyabihat ditandai, dan tombol mic melayang mengubah reader menjadi mode recite/setoran tanpa pindah layar. Posisi terakhir tersimpan (`ActiveQuranPosition`, continue reading).

### Dengar murottal

- Track player + `MusicService`, pilihan qari (`ReciterPicker`, `GaplessReciter` vs `GappedReciter`), unduhan audio per qari (`ReciterAudioDownloadScreen`, `deleteAllAudioFiles`), timing ayat untuk highlight.
- **[Inferensi]** Dua mode audio: gapless (satu file mengalir, timing memetakan posisi) dan per ayat. Audio diunduh di latar dan bisa dihapus per qari untuk hemat ruang.

### Hafalan / tasmi' (recite + koreksi kesalahan)

- `MicRecordingService`, `startRecite`, `ReciteTimerBox`, `MistakeDetection`, `stopOnMistake`/`CorrectionShouldStopOnMistakeSheet`, `MistakeHistory`, `showWordMistakeModal`, `DominantMistakeType`, `MistakeFrequency`, jenis kesalahan termasuk `ExtraWords` dan `TashkeelMistakeType`, `isCorrectedMistakesDottedEnabled`, ambang `minMistakes`, bunyi `error.wav`/`ding.wav`.
- **[Inferensi]** Flow setoran: pilih rentang (surah/halaman/ayat) → mushaf terbuka, kata bisa disembunyikan → pengguna membaca, audio distream ke server → kata yang terbaca benar terungkap/terhighlight, kesalahan ditandai per kata (kata terlewat, kata tambahan, kesalahan harakat/tasykil) → opsi berhenti dan mengoreksi saat salah, atau lanjut dan melihat ringkasan di akhir → riwayat kesalahan tersimpan dan dianalisis (jenis kesalahan dominan, frekuensi per kata/halaman, heatmap mushaf).

### Muraja'ah terjadwal (SRS)

- `ts-fsrs` + `FSRS6Algorithm`/`FSRS7Algorithm`, `SrsDailyTasksScreen`, `SrsBacklogScreen`, `SrsPagesOverviewScreen`, `SrsExplanationScreen`, `SrsSettings`, target retensi, ring tugas harian, widget SRS rings, string seperti "Not tracked yet. Recite this page once and the scheduler takes it from there."
- **[Inferensi]** Setiap halaman yang pernah disetorkan masuk penjadwalan FSRS (algoritma spaced repetition modern): aplikasi menyusun tugas muraja'ah harian per halaman/rentang, ada backlog bila tertinggal, dan hasil setoran (jumlah kesalahan) menjadi nilai (grade) yang memperbarui jadwal. Ini "memori" hafalan versi Tarteel, dan sebagian logikanya dibantu server (worker onboarding SRS).

### Spot testing

- `SpotTestSession`, `advanceSpotTestRound`, `selectSpotTestHintStrategy`, `HiddenWord`, insight dan streak khusus spot test.
- **[Inferensi]** Kuis acak: aplikasi memilih titik acak dari hafalan, menyembunyikan kata, pengguna melanjutkan bacaan; ada strategi petunjuk bertingkat. Cocok sebagai mode uji hafalan singkat.

### Progres, streak, goal, premium

- `currentStreak`, `longestStreak`, `StreakFreeze`, kalender streak, `GoalsScreen`, achievements, leaderboard komunitas, widget streak/SRS/ayat harian/recite/search.
- Premium via RevenueCat: `PremiumUpsell`, `MistakeDetectionUpsell`, `MutashabihatUpsell`, free trial. **[Inferensi]** Deteksi kesalahan penuh dan sebagian fitur lanjutan dikunci langganan.

## 7. Yang relevan diambil untuk Muroqib

Pola dan flow, bukan kode/aset:

1. **Data per kata sebagai fondasi.** Tabel kata dengan ID global + layout halaman (kata↔baris↔halaman) adalah prasyarat highlight, koreksi per kata, dan mushaf per lembar. Rancang skema Muroqib sejak awal di level kata, bukan per ayat saja.
2. **Reader sebagai pusat, mic FAB mengubah mode.** Baca, dengar, dan setoran terjadi di tampilan mushaf yang sama; posisi ayat selalu terlihat sampai lembar mana.
3. **Koreksi per kata dengan taksonomi kesalahan.** Kata terlewat, kata tambahan, kesalahan tasykil/harakat; opsi "berhenti saat salah" vs "lanjut, ringkasan di akhir"; bunyi umpan balik singkat; riwayat kesalahan per kata.
4. **Hidden words untuk hafalan.** Menyembunyikan kata/ayat yang belum terbaca, terungkap seiring bacaan benar.
5. **SRS FSRS untuk muraja'ah.** Halaman yang disetorkan masuk jadwal; tugas harian, backlog, grade dari hasil setoran. Library FSRS tersedia bebas (`ts-fsrs` untuk JS; untuk Kotlin perlu port/implementasi sendiri dari spesifikasi FSRS yang terbuka).
6. **Spot test.** Uji titik acak dengan petunjuk bertingkat sebagai mode latihan kedua selain setoran penuh.
7. **Audio per ayat + timing.** Murottal streaming/unduh per ayat dengan tabel timing untuk highlight; unduhan resumable dan pengelolaan cache per qari.
8. **Pencarian offline FTS.** Indeks trigram + unicode di SQLite lokal.
9. **Onboarding yang langsung praktik.** Coba baca → lihat koreksi → atur target, bukan tur fitur.
10. **Streak, goal, widget, notifikasi terjadwal** sebagai pengikat kebiasaan, secukupnya.

Perbedaan yang harus diputuskan sadar: Tarteel mengandalkan **server** untuk pengenalan suara dan sebagian SRS, sedangkan Muroqib direncanakan memakai **model AI ringan lokal** di dalam APK. Konsekuensinya: ukuran APK Muroqib akan memuat model (Tarteel tidak), akurasi koreksi lokal perlu dibuktikan, dan flow harus tetap jalan offline. Font per halaman ala QCF juga membuat APK membengkak 89 MB; Muroqib sebaiknya memilih satu gaya mushaf dulu dan mempertimbangkan unduh font/layout per kebutuhan.

## 8. Yang TIDAK diambil

- Kode JS/native, bundle Hermes, dan hasil decompile apa pun.
- Font QCF/DigitalKhatt/KFGQPC, database `quran-data`/`search-data`/`reciter-audio-timing`, audio, gambar, dan string resource Tarteel. Semua aset Muroqib harus dari sumber berlisensi jelas (mis. data Quran dari sumber terbuka yang terverifikasi, font mushaf berlisensi bebas, audio qari dengan izin distribusi).
- Nama, merek, dan identitas visual Tarteel.
- Endpoint server Tarteel (`api.tarteel.ai`, `voice-v2.tarteel.io`, CDN-nya) tidak dipakai; hanya dicatat sebagai observasi arsitektur.

## 9. Unknown

- Isi split ABI/density (library native, mesin audio/mic native) tidak ada di file ini.
- Detail protokol streaming suara ke server (format audio, pesan WebSocket, latensi) tidak dianalisis; tidak relevan bila Muroqib lokal penuh.
- Skema database lokal pengguna (riwayat, SRS, streak) tidak teramati karena dibuat saat runtime; yang teramati hanya database bawaan.
- Analisis kelas JADX belum berhasil karena OOM; nama layar/flow direkonstruksi dari identifier bundle dan manifest, belum diverifikasi dengan menjalankan aplikasi.
- Sumber lisensi font QCF dan data layout tidak dinilai di dokumen ini.
