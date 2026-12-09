# Bedah Mendalam 03 — Bundle JS/Hermes, Endpoint, Flow Fitur (Tarteel)

Tanggal: 10 Desember 2026. Dikerjakan di box lime (REA 7.0.0, heap JADX 4 GB).
Melengkapi `01-tarteel-reference.md`, bukan mengulanginya. Wilayah laporan ini:
bundle, endpoint, dan flow fitur dari identifier.

**Clean-room:** yang diambil hanya identifier layar/route, nama fitur, domain,
dan nama event dari strings bundle. Tidak ada kode yang didecompile untuk
disalin, tidak ada aset yang diekstrak untuk dipakai ulang.

**Koreksi arah dari fahmy (10 Desember 2026):** hasil REA hanya referensi.
UI/UX Muroqib tidak boleh sama persis seperti Tarteel. Bagian 6 memisahkan
pola fungsional umum yang wajar diadopsi, ciri khas Tarteel yang tidak
ditiru, dan usulan arah UI/UX Muroqib yang berbeda.

Label: **[Observasi]** = terlihat langsung di strings/inventaris.
**[Inferensi]** = rekonstruksi dari identifier, belum diverifikasi dengan
menjalankan aplikasi.

## 1. Bundle: Hermes bytecode, bukan JS biasa

- **[Observasi]** `assets/index.android.bundle` berukuran 23.379.520 byte
  (22,3 MiB). Empat byte pertama `c6 1f bc 03 c1 03 19 1f` adalah magic
  Hermes bytecode; u32 berikutnya bernilai 98 (versi bytecode Hermes).
  Jadi ini bytecode Hermes terkompilasi, bukan JavaScript teks.
- **[Observasi]** Strings ASCII yang terbaca: 28.291 potongan, 24.068 unik.
  Tabel string Hermes tidak berdelimiter, jadi identifier yang berurutan
  sering menempel satu sama lain (mis. `...ScreenOnboardingRecite...`).
  Identifier di laporan ini dipilah dengan pola kebab-case (testID),
  CamelCase, dan konteks domain; yang menempel dicatat apa adanya sebagai
  bukti, bukan ditebak batasnya.
- **[Inferensi]** Konsekuensi metode: analisis bundle yang masuk akal adalah
  inventaris identifier/route/domain/event seperti laporan ini. Membaca
  logika dari bytecode Hermes tidak diperlukan untuk rancangan Muroqib dan
  tidak dilakukan.

## 2. Native code: tidak ada .so di APK ini

- **[Observasi]** Inventaris zip: 3.405 entri, **0 file `.so`**, 10 file dex
  (`classes.dex` sampai `classes10.dex`, total ±74 MB). Ini base split;
  library native (Hermes, Nitro, Reanimated, dsb.) ada di split ABI
  terpisah yang tidak ikut terunduh.
- **[Inferensi]** Implikasi buat Ghidra/Hopper: tidak ada target native di
  APK ini, jadi kedua engine tidak punya bahan di sini. Yang bisa dibedah
  dari base split adalah dex (JADX) dan bundle Hermes (strings). Kalau
  suatu saat butuh analisis native, yang harus diambil adalah split
  `config.arm64_v8a` (atau ABI lain) dari sumber yang sama, bukan base ini.
- **[Observasi]** Di lime, `inspect-android-package` dan
  `search-android-classes` atas APK 190 MB ini selesai exit 0 (±21 detik
  masing-masing), jadi jalur JADX sekarang tidak lagi mentok memori seperti
  di sandbox.

## 3. Endpoint dan domain yang terlihat

Semua **[Observasi]** dari strings; skema `https://` sering terpotong
menempel string sebelumnya (`tps://...`), domain dan path-nya utuh.

### Layanan inti Tarteel

| Domain | Bukti path/konteks | Peran [Inferensi] |
|---|---|---|
| `voice-v2.tarteel.io` | muncul 2x, tanpa path terbaca | Server koreksi suara streaming (tasmi' online) |
| `api.tarteel.io` | `/v1/apple-sign-in`, `/v1/aad/schedule`, `/v1/profile/insider/leave` | API utama akun/profil |
| `audio-cdn.tarteel.ai` | `/quran/alafasy/001003.mp3`, `002255.mp3` (9 kemunculan) | CDN audio murottal per ayat, pola nama `SSSAAA.mp3` |
| `static-cdn.tarteel.ai` | `/logo/now-playing-artwork.png`, `/asset-manifests/manifest-...` | Aset statis + manifest unduhan |
| `srs-onboarding.worker.tarteel.ai` | `/v1/account/authenticate` | Worker khusus onboarding SRS |
| `support.tarteel.ai`, `feedback.tarteel.ai`, `tarteel.ai` | teks bantuan/feedback | Web pendukung |

Path API lain yang terbaca (potongan, batas akhir sering menempel string
berikutnya): `/v1/account/create`, `/v1/account/authenticate_with_token`,
`/v1/account/heartbeat`, `/v1/account/activate_trial_offer`,
`/v1/profile/hydrate`, `/v1/profile/bookmarks`,
`/v1/profile/manual_memorization_entries`, `/v1/profile/mistakes/remove`,
`/v1/profile/quran_sessions`, `/v1/profile/recordings`,
`/v1/profile/spot_test_saved_ranges`, `/v1/profile/srs_onboarding`,
`/v1/profile/srs_settings`, `/v1/profile/user_session_audio`,
`/v1/profile/wirds`, `/v1/leaderboards/group_leaderboards`,
`/v1/leaderboards/report_stats`, `/v1/alim/apply/status`,
`/v1/mobile/minimum-supported-version`.

**[Inferensi]** Bentuknya REST `/v1/...` dengan sumber daya profil sebagai
pusat sinkronisasi (kesalahan, sesi, rekaman, pengaturan SRS, rentang spot
test semua di bawah `/v1/profile/`). Artinya data hafalan pengguna hidup di
server dan disinkronkan antar perangkat. Ini berbeda mendasar dari rencana
Muroqib yang lokal di perangkat; dicatat sebagai keputusan sadar, bukan
kekurangan.

### Layanan pihak ketiga

- **[Observasi]** Analytics/eksperimen: `api.mixpanel.com` (Mixpanel, 47
  kemunculan kata), `cdn.growthbook.io/api/features/prod_...` (GrowthBook
  feature flag), Sentry (`o298228.ingest.sentry.io`,
  `o447951.ingest.sentry.io`, 418 kemunculan kata), Firebase (76),
  RevenueCat (13, paywall), Amplitude (9), Notifee (38, notifikasi lokal).
- **[Observasi]** Kata `websocket` muncul 13x, `wss` 11x, `graphql` 21x,
  `supabase` 8x. **[Inferensi]** Kanal realtime untuk koreksi suara sangat
  mungkin WebSocket ke `voice-v2.tarteel.io`, tapi skema/path persisnya
  tidak terbaca utuh dari strings, jadi ini belum bukti.
- **[Observasi]** Nama event/fungsi logging yang terbaca antara lain
  `logEvent`, `logGroupstreak`, `trackFeatureUsage`,
  `trackCustomPaywallImpression`, `trackDownloadEvent`,
  `logSpotTestInsightShown` (menempel konteks), `FREE_SPOT_TEST_QUESTIONS_PER_DAY`.
  **[Inferensi]** Kuota spot test gratis per hari ditegakkan di klien
  dan/atau server; angka persisnya tidak terbaca.

## 4. Identifier layar dan fitur

**[Observasi]** Nama layar (CamelCase `*Screen`) yang terbaca bersih antara
lain: `OnboardingCorrectScreen`, `OnboardingProgressScreen`,
`OnboardingRecite...`, `OnboardingMemorizedScreen`, `GoalsScreen`,
`AchievementsScreen`, `HiddenAyahsSettingsScreen`, `ListeningSettingsScreen`,
`GlobalSettingsScreen`, `AccountScreen`, `EmailLogInScreen`,
`EmailVerificationScreen`, `FinishPasswordResetScreen`, `AlimProgramScreen`,
`BetaTestingSettingsSelectModel...Screen`, `DeveloperToolsScreen`,
`FinalScoreScreen`, `CompletionsTestScreen`, `HelpScreen`, `AboutScreen`.

**[Observasi]** testID kebab-case per keluarga fitur (pilihan yang bersih):

- Onboarding: `onboarding-mic`, `onboarding-swipe-arrow`, `srs-onboarding`,
  `srs-onboarding-mic-button` (menempel), `srs-onboarding-done`.
- Reader/mushaf: `quran-reader-adaptive-page`, `quran-reader-vertical-list`,
  `quran-reader-ayah-number`, `quran-reader-show-next`, `reader-reciter`,
  `reader-ayah-kebab-menu`, `mushaf-layout`, `mushaf-layout-tajweed`,
  `mushaf-arabic-font`, `mushaf-translation`, `mushaf-transliteration`,
  `hidden-ayahs`, `hidden-ayah-markers`, `highlights-hidden-words`.
- Setoran/koreksi: `recite-mic`, `controls-recitation`,
  `recitation-lock-to-page`, `recitation-resumable`, `correction-enable`,
  `correction-stop-on-mistake`, `correction-diacritics`,
  `correction-warning`, `controls-advance-on-first-mistake`,
  `controls-mistake-mutashabihat`, `controls-mistake-removal`,
  `controls-session-mistakes`, `mistake-threshold`,
  `mistake-feedback-sound`, `mistake-feedback-vibration`,
  `mistake-feedback-audio`, `reader-mistake-added`,
  `context-report-missed-mistake`.
- Riwayat/sesi: `session-history`, `session-stats-history` (menempel),
  `session-card`, `session-replay`, `controls-mistake-history`,
  `modal-info-card-frequent-mistakes`, `ayah-stats`, `breakdown-surah`.
- SRS/muraja'ah: `srs-backlog` (menempel), `srs-heatmap-play`,
  `srs-heatmap-detail`, `srs-heatmap-lens`, `srs-review`,
  `srs-memorization-target`, `srs-memorization-target-weekly`,
  `srs-memorization-target-daily` (menempel), `srs-advanced-target-retention`,
  `srs-simulator`, `srs-insight`, `backlog-group`, `backlog-soon`,
  `memorization-target`, `memorization-selection`, `re-memorize`,
  `off-platform-memorization`, `manual_memorization_entries` (path API).
  Konstanta `FSRS_DECAY`, `FSRS_FACTOR`, `FSRS5_DEFAULT_DECAY`,
  `FSRS6_DEFAULT_DECAY` menguatkan temuan lama: penjadwalan FSRS.
- Spot testing: `spot-testing`, `spot-test`, `spot-testing-peek`,
  `spot-testing-range`, `spot-testing-saved-ranges`,
  `spot-testing-question-footer-streak`, `spot-testing-final-score`,
  `spot-testing-summary`, `spot-suggestions`, `spot-quota-upsell`.
- Streak/goal: `streak-milestone`, `streak-saver`, `reminders-streak`,
  `add-goal`, `review-settings-goal`, `GoalsScreen`, `AchievementsScreen`.
- Audio/unduhan: `controls-reciter-picker`, `listening-reciter`,
  `listening-manage-downloads-reciter-audio`, `downloads-surah` (menempel),
  `session-bounds-audio`.
- Premium/komunitas: `premium-nux-continue`, `controls-premium-upsell`,
  `hifz-network`, `hifz-network-card-visibility`, `family_group`,
  `community_group`, `leaderboards` (path API).

**[Observasi]** Kata `tasmi` tidak muncul sebagai identifier; istilah
internal mereka adalah recitation/recite + mistake detection. `widget`
tidak muncul sebagai testID kebab di bundle ini.

## 5. Peta flow

Semua **[Inferensi]** dari identifier di atas, kecuali yang ditandai
Observasi. Belum ada flow yang diverifikasi dengan menjalankan aplikasi.

### Onboarding
Layar progres + layar recite khusus onboarding (`OnboardingProgressScreen`,
`OnboardingRecite...`, `onboarding-mic`) dan layar koreksi
(`OnboardingCorrectScreen`) menunjukkan pengguna langsung disuruh membaca
dan dikoreksi sejak awal, bukan cuma mengisi formulir. Ada jalur terpisah
`srs-onboarding` dengan worker sendiri (`srs-onboarding.worker.tarteel.ai`)
dan layar `OnboardingMemorizedScreen` untuk menandai hafalan yang sudah
dimiliki. **[Inferensi]** Urutannya kira-kira: sambutan → praktik baca
dengan mic → hasil koreksi pertama → tandai hafalan lama → target SRS →
selesai (`srs-onboarding-done`), dengan paywall premium menyela di tengah
(`premium-nux-continue`, `quran-reader-trial-offer`).

### Reader mushaf
Reader adalah pusat aplikasi: halaman adaptif atau daftar vertikal
(`quran-reader-adaptive-page`, `quran-reader-vertical-list`), pilihan
layout mushaf termasuk tajwid berwarna (`mushaf-layout-tajweed`), font
Arab/terjemahan/transliterasi terpisah, ayat tersembunyi
(`hidden-ayahs`, `highlights-hidden-words`), dan pemilih qari dari dalam
reader (`reader-reciter`). **[Inferensi]** Mode baca, dengar, dan setoran
adalah keadaan dari layar yang sama, bukan tiga aplikasi terpisah.

### Mode setoran (mic)
Tombol mic di reader (`recite-mic`) mengubah reader jadi mode setoran:
bacaan dikunci ke halaman (`recitation-lock-to-page`), sesi bisa dilanjutkan
(`recitation-resumable`), dan koreksi berjalan ke server
(`voice-v2.tarteel.io`). Pengaturan koreksi: berhenti saat salah
(`correction-stop-on-mistake`, `controls-advance-on-first-mistake`),
sensitivitas ambang (`mistake-threshold`), koreksi harakat/tasykil
(`correction-diacritics`), peringatan ayat mirip
(`controls-mistake-mutashabihat`), serta umpan balik bunyi/getar
(`mistake-feedback-sound`, `mistake-feedback-vibration`).

### Koreksi dan riwayat kesalahan
Kesalahan ditandai di tempat (`reader-mistake-added`), bisa dihapus manual
(`controls-mistake-removal`, path `/v1/profile/mistakes/remove`), dan
pengguna bisa melaporkan kesalahan yang terlewat sistem
(`context-report-missed-mistake`). Riwayatnya berlapis: per sesi
(`controls-session-mistakes`, `session-history`, `session-replay`), per
ayat (`ayah-stats`), per surah (`breakdown-surah`), dan kartu kesalahan
tersering (`modal-info-card-frequent-mistakes`).

### SRS / muraja'ah
Target hafalan harian/mingguan (`srs-memorization-target-daily/weekly`),
antrean backlog untuk hafalan lama yang belum punya data
(`backlog-group`, `backlog-soon`), heatmap kekuatan per halaman
(`srs-heatmap-*`), target retensi yang bisa diatur
(`srs-advanced-target-retention`), simulator jadwal (`srs-simulator`), dan
insight (`srs-insight`). **[Inferensi]** Ini SRS penuh gaya Anki/FSRS yang
ditanam ke mushaf, bukan sekadar pengingat muraja'ah.

### Spot testing, streak, goal
Spot test mengambil rentang hafalan tersimpan (`spot-testing-saved-ranges`),
bertanya acak dengan opsi intip (`spot-testing-peek`), skor akhir
(`spot-testing-final-score`), dan kuota gratis harian
(`FREE_SPOT_TEST_QUESTIONS_PER_DAY`, `spot-quota-upsell`). Streak punya
milestone dan penyelamat (`streak-milestone`, `streak-saver`), goal dan
pencapaian punya layar sendiri (`GoalsScreen`, `AchievementsScreen`).

## 6. Pemisahan untuk Muroqib (koreksi fahmy)

### 6.1 Pola fungsional umum yang wajar diadopsi
Ini pola yang lazim di aplikasi hafalan/reader mana pun, bukan khas satu
produk:

- Reader mushaf sebagai pusat; baca, dengar, dan setoran adalah mode dari
  layar yang sama, mic mengubah mode tanpa pindah konteks.
- Kata/ayat tersembunyi untuk latihan mengingat, dibuka bertahap.
- Koreksi per kata dengan taksonomi kesalahan (terlewat, tambahan,
  harakat) dan opsi berhenti saat salah.
- Riwayat kesalahan per sesi/ayat dan daftar kesalahan tersering sebagai
  bahan muraja'ah.
- Penjadwalan muraja'ah berbasis riwayat (SRS) + antrean backlog untuk
  hafalan lama.
- Uji acak (spot test) atas rentang hafalan dengan opsi intip.
- Onboarding yang langsung praktik membaca, bukan formulir panjang.
- Audio per ayat dari CDN + unduh offline atas permintaan.

### 6.2 Khas Tarteel yang TIDAK ditiru
- Tampilan dan susunan layarnya: struktur tab, kartu, FAB, heatmap ring,
  gaya paywall/NUX premium, dan urutan onboarding mereka.
- Istilah dan branding: nama fitur mereka (spot testing sebagai nama
  produk, Hifz Network, Alim Program, insider, streak saver), penamaan
  layar/testID, dan teks antarmuka mereka dalam bahasa apa pun.
- Aset visual: font mushaf per halaman mereka, ikon, bunyi umpan balik
  (`assets/audio/*.wav`), artwork.
- Model bisnis yang menempel ke flow: kuota spot test gratis, upsell di
  tengah koreksi, trial offer di reader. Muroqib belum memutuskan
  monetisasi; jangan warisi pola paywall-nya secara tidak sadar.
- Arsitektur server-sentris mereka (koreksi di `voice-v2`, data profil
  tersinkron). Muroqib dirancang lokal; itu pembeda, bukan kekurangan.

### 6.3 Usulan arah UI/UX Muroqib yang berbeda
- **Beranda berbasis lembaran, bukan feed kartu.** Layar utama menampilkan
  posisi terakhir dalam mushaf (juz/halaman/ayat) sebagai penanda fisik
  seperti pembatas buku, dengan tiga aksi besar: Lanjut Baca, Setoran,
  Muraja'ah Hari Ini. Tanpa streak pill, tanpa ring skor.
- **Setoran sebagai sesi majelis.** Mode setoran memakai istilah dan alur
  setoran pesantren: pilih maqra' (rentang), baca, kesalahan dicatat
  sebagai catatan semakan di margin halaman, hasil akhir berupa daftar
  catatan per ayat yang bisa dibuka kembali seperti buku catatan guru.
  Bukan skor persen dan bukan layar final score.
- **Muraja'ah sebagai jadwal, bukan heatmap.** Antrean hari ini ditampilkan
  sebagai daftar halaman/ayat yang jatuh tempo dengan alasan singkat
  ("sering salah di ayat ini", "sudah 6 hari"), bukan peta warna. Kekuatan
  hafalan cukup ditunjukkan per juz dengan batang sederhana.
- **Bahasa dan istilah Indonesia/Jawa pesantren** (setoran, semakan,
  maqra', muraja'ah, hafalan) menggantikan istilah produk Inggris.
- **Tanpa akun dan tanpa paywall di MVP**: semua data lokal, unduhan model
  saat pertama setoran adalah satu-satunya momen "online" yang terasa,
  ditampilkan jujur sebagai persiapan alat semak.
- **Reader tenang**: satu gaya mushaf dulu, terjemahan/tafsir sebagai panel
  bawah yang ditarik, bukan tab-tab ramai. Pengaturan dikelompokkan per
  kebutuhan (Tampilan Mushaf, Semakan, Audio, Data), bukan meniru susunan
  pengaturan mereka.

## 7. Unknown

- Protokol persis ke `voice-v2.tarteel.io` (skema, format audio, pesan)
  tidak terbaca dari strings; tidak ditebak.
- Urutan layar onboarding dan navigasi persisnya adalah inferensi
  identifier, belum observasi menjalankan aplikasi.
- Angka kuota spot test, ambang mistake default, dan parameter FSRS yang
  dipakai tidak terbaca sebagai nilai.
- Isi split ABI (native) tidak ada di APK ini; analisis Ghidra/Hopper
  menunggu split itu kalau memang dibutuhkan.
