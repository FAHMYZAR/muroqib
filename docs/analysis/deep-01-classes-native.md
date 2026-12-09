# Bedah Mendalam 01 — Kelas, Modul Native, Manifest, Signing (Tarteel)

Perdalam dari `01-tarteel-reference.md`. Kali ini JADX benar-benar jalan (di box lime, heap 4 GB),
jadi inventaris kelas dan member kelas kunci teramati langsung, bukan lagi dari strings dex.
Clean-room: hanya nama kelas/struktur/flow yang dicatat; tidak ada kode decompile atau aset yang
disalin untuk dipakai ulang. **[Observasi]** = terlihat dari bukti, **[Inferensi]** = kesimpulan.

## 1. Identitas, versi, split, signing

| Hal | Nilai |
|---|---|
| Package | `com.mmmoussa.iqra` |
| Versi | 5.83.7 (versionCode 432) |
| minSdk / targetSdk / compileSdk | 24 / 36 / 36 |
| Ukuran file | 198.622.256 byte, 3.405 entri, 10 file dex, 26.392 kelas, 3.405 resource |
| Jenis | Base split APK: `requiredSplitTypes=base__abi,base__density`, `com.android.vending.splits.required=true`, stamp `STAMP_TYPE_DISTRIBUTION_APK` dari Play Store, derived.apk.id=3 |
| Signing | Skema v2 + v3 (v1 dan v3.1 tidak ada), digest sha256 cocok dengan APK |
| Sertifikat | CN=Mohamed Moussa (self-signed), RSA, serial 748A1F8E, berlaku 2016-01-31 s.d. 3014-06-03, fingerprint sha256 `efbcb80120660d07b8f123768fe05884649023bd0ab438545633b33b83de76dc` |
| Source stamp | Sertifikat Google Android (Mountain View), fingerprint `3257d599...bbd6d` |

**[Observasi]** Folder `lib/` kosong total: tidak ada satu pun `.so` di base split ini. Split ABI
(arm64-v8a/armeabi-v7a/x86_64) dan split density tidak ikut terunduh, jadi library native
(Hermes, Nitro C++, MMKV, Skia, Sentry NDK, dsb.) **tidak bisa dibedah dari file ini** — ini
keterbatasan eksplisit, bukan kelalaian. `extractNativeLibs=false` di application tag.

Evidence: inspect-android-package `ev_f4367250cf006b04e61b05dad997896678abacd8de189d43e451df5ef92009bf`
(summary `ev_62b37189b7ffcafcf88e19fe98ab4312150a609b6d7574bda73e554c5b8a6096`),
inspect-apk-signature `ev_85da5c771c67420d8a498739bb5cd35c7c504488f6e251db9f619a69251b95e9`,
decode-android-resources `ev_56751f47a2ee70d64101dd19722bd15a3fec26adba1d436192d7fbd2aeb2687f`.

## 2. AndroidManifest lengkap

Application: `com.mmmoussa.iqra.MainApplication`, `allowBackup=false`, `supportsRtl=true`,
`networkSecurityConfig=@xml/network_security_config`, theme AppTheme, ikon launcher + round.
Uses-feature: touchscreen, **microphone**. Uses-library: androidx.window.extensions/sidecar.
Komponen terdaftar: **21 activity, 19 service, 33 receiver, 14 provider, 47 meta-data**,
23 komponen exported=true.

### Permission (26)

Inti produk: `RECORD_AUDIO`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MICROPHONE`,
`FOREGROUND_SERVICE_MEDIA_PLAYBACK`, `FOREGROUND_SERVICE_DATA_SYNC`, `MODIFY_AUDIO_SETTINGS`,
`POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, `WAKE_LOCK`,
`RUN_USER_INITIATED_JOBS`, `VIBRATE`, `INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE`,
`BLUETOOTH`, `DETECT_SCREEN_CAPTURE`, `ACCESS_NOTIFICATION_POLICY`,
`BROADCAST_CLOSE_SYSTEM_DIALOGS`, `DOWNLOAD_WITHOUT_NOTIFICATION`.
Warisan/kompatibilitas: `READ/WRITE_EXTERNAL_STORAGE`.
Pihak ketiga: `com.android.vending.BILLING`, `com.google.android.c2dm.permission.RECEIVE` (FCM),
`BIND_GET_INSTALL_REFERRER_SERVICE`, `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (milik sendiri).

**[Inferensi]** Tiga tipe foreground service (microphone, mediaPlayback, dataSync) memetakan tiga
pekerjaan latar inti: rekam mic saat tasmi', putar murottal, dan sinkron/unduh data.

### Activity (21)

Milik aplikasi hanya satu: `MainActivity` (MAIN/LAUNCHER). Sisanya library: Intercom 11 activity
(lightbox, post, note, sheet, carousel, help center, survey, search, root, preview, bubble),
Google Sign-In hub + GoogleApiActivity, RevenueCat proxy Amazon billing + simulated store error,
Play Billing proxy v1/v2, Notifee NotificationReceiverActivity, ProcessPhoenix, PlayCore dialog.

**[Inferensi]** Seluruh UI produk hidup di satu activity React Native; activity lain murni SDK.

### Service (19)

| Service | Peran teramati dari nama/tipe |
|---|---|
| `com.mmmoussa.iqra.MicRecordingService` | Foreground service tipe microphone |
| `com.doublesymmetry.trackplayer.service.MusicService` | Pemutaran latar, mediaPlayback, intent MEDIA_BUTTON + MediaLibraryService |
| `com.eko.ResumableDownloadService` + `UIDTDownloadJobService` | Unduhan resumable, dataSync/user-initiated job |
| `com.mmmoussa.iqra.widget.AyahADayHeadlessService` | Kerja headless widget ayat harian |
| Firebase messaging (2) + FirebaseMessagingService | Push FCM |
| Intercom FCM service | Push Intercom |
| WorkManager system alarm/job/foreground (3) | Kerja terjadwal |
| Notifee ReceiverService + ForegroundService | Notifikasi terjadwal |
| ComponentDiscovery, TransportBackendDiscovery, JobInfoScheduler, RevocationBound, Room MultiInstanceInvalidation | Infrastruktur library |

### Receiver (33)

Milik aplikasi 15, hampir semua widget: AyahADay (provider + midnight), BootReceiver, Search,
Recite, ModeSelection, MultiMode, Streak (+small +midnight), SRS (+small), SRS Rings (+small),
SRS midnight. Library: downloader cancel, Firebase messaging/iid, WorkManager constraint proxy
(battery/storage/network) + reschedule + diagnostics, Amazon IAP, ProfileInstaller,
AlarmManager scheduler, Notifee reboot/alarm-permission/notification-alarm/block-state.
Action dominan: APPWIDGET_UPDATE x11, BOOT_COMPLETED x4, TIME_SET/TIMEZONE_CHANGED (widget
tengah malam), MESSAGING_EVENT x3.

### Provider (14)

FileProvider: downloader (com.eko), WebView, BlobUtil, Share, Intercom. Init provider:
Notifee, Firebase app, Intercom, Sentry (core + performance + NDK preload), AndroidX Startup,
FirebaseInit. Lainnya: performance StartTimeProvider.

### Intent-filter / deep link

Skema `tarteel://` x1; https/http BROWSABLE x7 dengan host `tarteel.ai`, `t.zip`,
`tarteel.go.link`, `download.tarteel.ai`, `get.tarteel.ai`. **[Inferensi]** Deep link untuk
kampanye/unduhan/share ayat masuk ke MainActivity (onNewIntent teramati di member kelas).

### Meta-data penting (47)

Sentry (tombstone, auto-init, gradle integrations), downloader notification_tap_uri,
appwidget.provider x11, FILE_PROVIDER_PATHS x5, Firebase (messaging auto-init, delegation,
default channel/color, data collection, component registrars x7), WorkManager/EmojiCompat/
Lifecycle/ProfileInstaller initializers, Play billing version, GMS version,
`com.facebook.soloader.enabled`, splits/stamp Play (bagian 1).

## 3. Kelas aplikasi sendiri (32 kelas top-level)

Query `com.mmmoussa.iqra` mengembalikan tepat 32 kelas (evidence
`ev_784fab92a2cea088c0fab20c43c4c99c88682cd48c113987617b707e50193988`): BuildConfig, R,
MainActivity, MainApplication, MicRecordingService, RNPackage, dan 26 kelas widget
(AyahADay alarm/headless/midnight/provider, Boot, ModeSelection, MultiMode copy/provider,
Recite, Search, SRS base/data/graphics/midnight/provider/small, SRS Rings provider/small,
Streak alarm/data/graphics/midnight/provider/small, WidgetMidnightAlarm, WidgetProviders).

Di luar package itu ada kode milik Tarteel lain yang teramati:
- `ai.tarteel.shared.*` — 121+ kelas, pola Kotlin Multiplatform (AndroidPlatform, Platform,
  DBManager, DriverFactory, SessionResponseParser, SpotTestResponseParser, app/AppManager).
  **[Inferensi]** Logika bersama (sesi, spot test, DB) ditulis KMP dan dipakai lintas platform.
- `com.margelo.nitro.tarteel.*` — modul Nitro buatan sendiri, lihat bagian 4.
- `srskit.*` — 81 kelas mesin SRS (chrono, middleware, schema, scheduler, model).

### Member kelas kunci (inspect-android-class)

- **MainActivity** (5 method, 0 field; evidence `ev_4abb1b5863d44da63521d930237283d1b97c721b4b258e7c82ba30a12909b3e9`):
  `createReactActivityDelegate`, `getMainComponentName`, `onCreate`, `onNewIntent`.
  **[Observasi]** Activity RN standar, tipis.
- **MainApplication** (7 method, 2 field; `ev_b5b4044302251d38ebd310026f1c1514dcd2c51e6adc0a839fe623c1738a09c6`):
  field `lastNightMode`, `reactHost$delegate` (Kotlin Lazy); method `getReactHost`,
  `applyCursorWindowSizeFix`, `onCreate`, `onConfigurationChanged`.
  **[Inferensi]** Arsitektur baru RN (ReactHost, bukan ReactNativeHost lama) + fix ukuran
  CursorWindow untuk SQLite besar + tema malam yang diingat.
- **RNPackage** (3 method; `ev_7ac4f5940890ee5ce5be261959ef54357c0a74aa927b69eac3ab082691153ad5`):
  `createNativeModules`, `createViewManagers`. Paket manual milik aplikasi di samping autolinking.
- **MicRecordingService** (8 method, 3 field; `ev_2943999c53a52c934856a5c99ff8724ea49f83807bfb32b3510e54501c972e15`):
  konstanta CHANNEL_ID=`mic_recording_channel`, NOTIFICATION_ID=1001; method
  `createNotification`, `createNotificationChannel`, `onBind`, `onCreate`, `onDestroy`,
  `onStartCommand`. **[Inferensi]** Service ini hanya menjaga proses + notifikasi foreground;
  perekaman/streaming mic-nya sendiri ada di modul Nitro (HybridMicStream), bukan di service ini.

## 4. Modul native React Native terdaftar

Bukti nama kelas Package/Module/Spec per modul (jumlah = kelas teramati untuk query itu):

| Modul | Kelas bukti | Jumlah | Evidence |
|---|---|---|---|
| React Native core + TurboModule | `com.facebook.react.PackageList`, `ReactHost`, `turbomodule.core.TurboModuleManager` | 401+ (terpotong limit) | `ev_1bc78571...` |
| Nitro Modules | `com.margelo.nitro.NitroModulesPackage`, `JNIOnLoad`, `core.HybridObject` | 211 | `ev_fb46e8a4...` |
| Nitro SQLite | `com.margelo.rnnitrosqlite.RNNitroSQLitePackage`, `HybridNitroSQLiteOnLoad` | 7 | (query nitro) |
| Nitro MMKV + MMKV Tencent | `NitroMmkvPackage`, `HybridMMKVPlatformContext`, `com.tencent.mmkv.MMKV` | 20 | `ev_e31c9ea8...` |
| Nitro Tarteel (buatan sendiri) | `NitroTarteelPackage`, `HybridMicStream`, `HybridSrsManager`, `HybridSessionManager`, `HybridWidgetManager`, `HybridSpotTestManager`, `HybridRevisionManager`, `HybridCompletionManager`, `HybridStatsManager`, `HybridWirdGenerator`, `HybridAppManager`, `HybridAudioDebugManager`, `HybridScreenshotListener`, `STTConfig`, `AudioConfig` | 80+ | (query nitro) |
| Track Player | `TrackPlayerPackage`, `module.MusicModule`, `service.MusicService`, `NativeTrackPlayerSpec` | 22 | `ev_f0af88c0...` |
| Background Downloader | `com.eko.RNBackgroundDownloaderPackage`, `ResumableDownloadService`, `Downloader` | 55 | `ev_002ba893...` |
| Notifee | `io.invertase.notifee.*`, `app.notifee.core.Notifee/ForegroundService/Worker` | 42 | `ev_b1a03067...` |
| RevenueCat | `com.revenuecat.purchases.*` (CustomerInfo, EntitlementInfo, BillingFactory) | 401+ terpotong | `ev_229d2c95...` |
| Firebase | `io.invertase.firebase.*` 37 + `com.google.firebase.*` 209 | 252 | `ev_126941d0...` |
| Sentry | `io.sentry.*`, `io.sentry.android.*` 171 | 401+ terpotong | `ev_5b925229...` |
| Skia | `com.shopify.reactnative.skia.RNSkiaPackage/RNSkiaModule` | 18 | `ev_3773c28a...` |
| Reanimated | `com.swmansion.reanimated.ReanimatedPackage/NativeProxy` | 38 | `ev_afaa8003...` |
| Google Sign-In | `com.reactnativegooglesignin.RNGoogleSigninPackage/Module` | 14 | `ev_3d5abde6...` |
| Intercom | `com.intercom.reactnative.IntercomPackage/Module`, `io.intercom.android.*` | 121+ | `ev_0191f735...` |
| SRS kit | `srskit.chrono/middleware/schema/scheduler/model` | 81 | `ev_e4b2b8c6...` |

Tidak ditemukan kelas untuk query: expo (0), asyncstorage (0, nama package beda),
backgrounddownloader sebagai kata utuh (0; modulnya com.eko), safemodule (0).
AudioRecord sebagai nama kelas hanya muncul di Intercom (AudioRecordingUseCase/Manager),
bukan di kode Tarteel — konsisten dengan perekaman lewat HybridMicStream Nitro (C++/JNI).

**[Inferensi arsitektur]** Jembatan JS-native utama bukan bridge lama, melainkan Nitro
(HybridObject C++): mic streaming, SRS, sesi, widget, statistik, wird generator semuanya modul
Nitro buatan sendiri. Ini menjelaskan kenapa kelas Kotlin aplikasi sangat sedikit (32) —
logika native pindah ke C++ Nitro + KMP shared, yang .so-nya ada di split ABI yang hilang.

## 5. Library pihak ketiga utama (dari package + META-INF .version)

107 file `.version` AndroidX/Kotlin teramati. Yang menonjol: Compose UI/foundation 1.11.3 +
Material3 1.4.0 (widget/SDK modern), activity 1.13.0, core 1.18.0, lifecycle 2.10.0,
navigation 2.9.8, paging 3.4.1, Room 2.5.0, WorkManager 2.8.0, DataStore 1.2.1,
SQLite 2.4.0, window 1.5.1, webkit 1.14.0, Material 1.14.0-alpha04,
kotlinx-coroutines 1.9.0, databinding/viewbinding 8.10.1.
Dari package kelas: OkHttp/Okio, Retrofit, Chromium (439 kelas org.chromium — WebView/payment),
Checker Framework, Apache Commons, MessagePack, greenrobot, Timber, SLF4J.
**[Observasi]** Ada JUnit/Hamcrest di APK rilis (184+38 kelas) — sisa dependensi tes yang ikut
ter-bundle, bukan fitur.

## 6. Keterbatasan eksplisit

1. **Native .so tidak ada di file ini** (base split, lib/ kosong): Hermes engine, Nitro C++
   (termasuk implementasi HybridMicStream/STT), MMKV, Skia, Reanimated, Sentry NDK tidak bisa
   dibedah Ghidra/Hopper dari APK ini. Perlu split ABI untuk itu.
2. **Bundle JS Hermes bytecode** (`index.android.bundle`): logika UI/flow di bytecode, bukan
   sumber JS; analisisnya wilayah laporan lain dan sifatnya rekonstruksi identifier.
3. Kelas terpotong limit query untuk package raksasa (react, revenuecat, sentry: 401 = batas
   ambil, bukan total). Total keseluruhan pasti: 26.392 kelas.
4. Analisis statis saja, aplikasi tidak dijalankan; perilaku runtime (urutan flow persis,
   protokol streaming mic ke server) adalah inferensi dari nama kelas/manifest.
5. Nama kelas library yang ter-obfuscate (mis. app.notifee.core.a/b/c) tidak dipetakan balik.

## 7. Pelajaran buat Muroqib (clean-room, bukan tiruan)

- Satu activity + foreground service terpisah per pekerjaan latar (mic, playback, unduh)
  adalah pola yang terbukti untuk tasmi' + murottal; di Flutter padanannya foreground service
  Android tetap harus ditulis native (Kotlin) di sisi platform.
- Widget adalah permukaan produk serius di sini (11 widget, alarm tengah malam, boot receiver):
  ayat harian, streak, SRS rings, recite/search/mode. Muraja'ah Muroqib layak punya widget
  sejak awal rancangan, dengan UI/UX sendiri.
- Mesin SRS dan logika sesi dipisah sebagai modul bersama (srskit + ai.tarteel.shared);
  Muroqib bisa meniru pemisahan tanggung jawabnya, bukan kodenya.
- Mic streaming dipisah dari service notifikasi: service menjaga proses, modul native mengurus
  audio. Untuk model lokal Muroqib, batas yang sama berlaku (capture PCM vs UI vs inferensi).
