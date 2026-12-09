# Arsitektur — Muroqib

Rancangan teknis awal aplikasi Android Muroqib (`com.muroqib.ai`). Semua pilihan teknologi di dokumen ini **[usulan]** kecuali yang ditandai **[diputuskan fahmy]**. Keputusan final dicatat setelah riset model AI dan hasil bedah aplikasi referensi masuk.

## 1. Prinsip

- **Ringan**: Kotlin + XML Views **[diputuskan fahmy]**, dependensi seperlunya, hindari library besar yang hanya dipakai sedikit.
- **Offline-first**: fitur inti bekerja tanpa internet; jaringan hanya untuk unduhan tambahan (audio, data).
- **Lokal dan privat**: suara pengguna dan data hafalan tidak meninggalkan perangkat.
- **OOP dan folder rapi per fitur** **[diputuskan fahmy]**: tiap modul punya batas jelas (ui, domain, data) supaya pengerjaan bisa dibagi tanpa tabrakan file.
- **Satu modul aplikasi dulu** **[usulan]**: belum perlu multi-module Gradle; pemisahan cukup lewat package. Pisah modul hanya bila build mulai lambat atau batasnya benar-benar perlu ditegakkan compiler.

## 2. Pilihan teknologi (usulan + alasan + alternatif)

| Kebutuhan | Usulan | Alasan | Alternatif |
|---|---|---|---|
| Bahasa | Kotlin | Standar Android modern, ringkas, aman | Java murni (lebih panjang, tanpa keuntungan nyata) |
| UI | XML Views + ViewBinding **[diputuskan: XML ringan]** | Ringan, kontrol penuh atas tampilan mushaf, tidak menarik runtime Compose | Jetpack Compose (ditolak fahmy: berat) |
| Navigasi | Satu Activity + Fragment per layar, Navigation Component **[usulan]** | Transisi dan back stack terkelola | Activity per layar (sederhana, tapi state pemutar/tasmi' lebih sulit dibagi) |
| Database lokal | Room di atas SQLite | Query terverifikasi saat compile, migrasi terkelola, cocok dengan skema di DATA_MODEL.md | SQLite manual (lebih rawan salah), Realm/ObjectBox (dependensi besar) |
| Audio murottal | Media3 ExoPlayer | Penanda ayat butuh timing presisi, playlist per ayat, putar latar belakang + notifikasi media siap pakai | MediaPlayer bawaan (lebih ringan, tapi playlist/timing/background harus dirakit sendiri) — pertimbangkan bila ukuran APK jadi masalah |
| Rekam suara tasmi' | AudioRecord (PCM mentah) | Model STT lokal umumnya makan PCM; kontrol penuh atas buffer | MediaRecorder (keluaran file terkompresi, tidak cocok untuk streaming ke model) |
| STT Arab lokal | Model on-device, kandidat diriset terpisah (mis. keluarga Whisper kecil terkuantisasi / model khusus Al-Qur'an) lewat runtime ringan (mis. sherpa-onnx / whisper.cpp / TFLite) | Harus jalan offline di dalam APK **[diputuskan fahmy]** | SpeechRecognizer bawaan Android (sering butuh jaringan, akurasi Arab bacaan tidak terkendali) — hanya cadangan |
| Tugas latar | WorkManager | Pengingat setoran/muraja'ah, unduhan terjadwal | AlarmManager manual (lebih banyak edge case izin) |
| Asinkron | Kotlin Coroutines + Flow | Standar, ringan | RxJava (berat, tidak perlu) |
| Unduhan file | OkHttp atau HttpURLConnection **[usulan]** | Unduh audio/data dengan resume dan progres | — |
| minSdk / targetSdk | minSdk 26 (Android 8) **[usulan]**, target mengikuti Play Store terbaru | Menjangkau HP lama tanpa kehilangan API penting (AudioRecord, notifikasi media) | minSdk lebih tinggi bila model AI menuntutnya |

Ukuran APK: model STT kemungkinan komponen terbesar. Strategi **[usulan]**: model sebagai aset terpisah yang diunduh sekali saat pertama memakai tasmi' (dengan persetujuan dan info ukuran), atau dibundel bila ukurannya kecil. Keputusan menunggu hasil riset model.

## 3. Struktur folder project

Struktur package di dalam satu modul `app`, package dasar `com.muroqib.ai`:

```
app/src/main/java/com/muroqib/ai/
├── MuroqibApp.kt                 # Application, inisialisasi manual (tanpa DI framework berat)
├── ui/
│   ├── home/                     # beranda, lanjutkan bacaan, ringkasan progres
│   ├── mushaf/                   # tampilan halaman, navigasi surah/juz/halaman
│   ├── reader/                   # mode per ayat, panel arti/tafsir
│   ├── player/                   # panel pemutar murottal
│   ├── tasmi/                    # layar tasmi'/setoran, ringkasan hasil
│   ├── murajaah/                 # antrean muraja'ah, peta kekuatan hafalan
│   ├── progress/                 # statistik, riwayat setoran
│   ├── settings/                 # pengaturan, kelola unduhan
│   └── common/                   # widget bersama: penanda ayat, dialog, tema
├── domain/
│   ├── model/                    # AyatRef, RentangHafalan, HasilSesi, JenisKesalahan, ...
│   ├── tasmi/                    # mesin pencocokan bacaan (murni, bisa diuji tanpa Android)
│   ├── murajaah/                 # perhitungan kekuatan hafalan & penjadwalan
│   └── usecase/                  # kasus pakai per fitur bila logika mulai besar
├── data/
│   ├── db/                       # Room: entity, DAO, database, migrasi
│   ├── quran/                    # akses data teks/terjemahan/tafsir/pemetaan halaman
│   ├── repository/               # repository per fitur (MushafRepository, HafalanRepository, ...)
│   └── download/                 # unduhan audio/data, verifikasi checksum
├── audio/
│   ├── player/                   # pembungkus ExoPlayer, timing ayat, notifikasi media
│   └── recorder/                 # AudioRecord, buffer PCM, deteksi diam sederhana
├── ai/
│   ├── stt/                      # pembungkus model STT lokal (antarmuka + implementasi)
│   └── matcher/                  # normalisasi teks Arab + pencocokan kata (dipakai domain/tasmi)
└── util/                         # format angka Arab, tanggal, dsb.

app/src/main/
├── res/layout/                   # XML per layar, penamaan: activity_, fragment_, item_, dialog_
├── res/drawable/  res/values/    # tema, warna, string (strings.xml Bahasa Indonesia)
├── assets/quran/                 # data Quran bawaan (lihat strategi data)
└── AndroidManifest.xml
```

Aturan batas modul:

- `ui` hanya bicara ke `domain`/`data` lewat repository/use case, tidak menyentuh DAO atau model STT langsung.
- `domain/tasmi` dan `domain/murajaah` murni Kotlin tanpa dependensi Android, supaya logika pencocokan dan penjadwalan bisa diuji unit dengan cepat.
- `ai/stt` disembunyikan di balik antarmuka `SpeechRecognizerEngine` **[usulan nama]** agar model bisa diganti tanpa mengubah layar tasmi'.
- Injeksi dependensi manual di `MuroqibApp` **[usulan]**; Hilt/Koin hanya bila wiring manual mulai menyakitkan.

## 4. Alur data tasmi'

```
Mikrofon
  │  AudioRecord, PCM 16 kHz mono [usulan format mengikuti model]
  ▼
Recorder (audio/recorder)
  │  potongan audio streaming + deteksi diam
  ▼
STT lokal (ai/stt)
  │  teks Arab hasil kenali, sebagian (partial) dan final per segmen
  ▼
Normalisasi teks (ai/matcher)
  │  buang harakat/tashkeel, samakan bentuk huruf (mis. ة/ه, ي/ى, hamzah),
  │  samakan teks ayat target dengan cara yang sama
  ▼
Mesin pencocokan (domain/tasmi)
  │  bandingkan kata demi kata dengan urutan kata ayat target,
  │  toleransi: kata terlewat, kata tertukar, pengulangan kata (pengguna mengulang),
  │  hasilkan peristiwa: KataBenar, KataSalah, KataTerlewat, BerhentiLama, AyatSelesai
  ▼
Layar tasmi' (ui/tasmi)
  │  tandai kata/ayat di mushaf, geser halaman bila perlu,
  │  tampilkan petunjuk bertahap bila berhenti lama
  ▼
Penyimpanan hasil (data/repository → Room)
     sesi, kesalahan per ayat, skor → memperbarui kekuatan hafalan & jadwal muraja'ah
```

Catatan penting:

- Pencocokan tidak menuntut transkrip STT sempurna. Karena teks target diketahui persis (rentang ayat yang dipilih), tugas AI adalah **mengikuti posisi** dalam teks itu, bukan mentranskrip bebas. Ini jauh lebih mudah dan lebih akurat: mesin pencocokan mencari kata yang diucapkan di sekitar posisi saat ini.
- Peristiwa kesalahan dicatat dengan posisi ayat + kata, jenis kesalahan, dan waktu, agar ringkasan dan muraja'ah punya data nyata (lihat DATA_MODEL.md).
- Bila pengguna mengulang kata/ayat (wajar saat hafalan), mesin harus mengenalinya sebagai pengulangan, bukan kesalahan beruntun.
- Ambang "berhenti lama" dan tingkat petunjuk dapat diatur pengguna.
- Audio sesi tidak disimpan secara default **[usulan privasi]**; opsi simpan rekaman setoran bisa dipertimbangkan nanti dengan persetujuan eksplisit.

## 5. Strategi data Quran lokal

Data yang dibutuhkan: teks Arab per ayat, pemetaan ayat ↔ halaman/juz, terjemahan, tafsir, transliterasi, timing audio per ayat.

Usulan strategi:

1. **Data inti dibundel di APK** sebagai database SQLite siap pakai di `assets/quran/` (teks, pemetaan halaman/juz, terjemahan). Ukuran teks Quran + terjemahan relatif kecil (orde beberapa MB), sehingga baca dan arti langsung offline sejak instal.
2. **Tafsir dan audio diunduh per kebutuhan** karena jauh lebih besar; unduhan diverifikasi checksum dan bisa dihapus dari pengaturan.
3. **Database data Quran dipisah dari database pengguna**: data Quran bersifat baca-saja dan bisa diganti saat update; riwayat hafalan pengguna di database Room tersendiri yang tidak pernah ditimpa update data. Skema keduanya di DATA_MODEL.md.
4. **Sumber data harus terverifikasi dan berlisensi jelas** (teks, terjemahan, tafsir, audio, pemetaan halaman). Sumber final **[belum diputuskan]** — jangan mengambil data dari aplikasi referensi hasil bedah tanpa memeriksa lisensinya.
5. Font Arab mushaf dibundel sebagai aset font; pilihan font mengikuti mushaf yang dipakai pemetaan halamannya **[menunggu keputusan sumber data]**.

## 6. Audio murottal

- Playlist per ayat (satu berkas per ayat) atau satu berkas per surah + tabel timing ayat. Berkas per ayat lebih sederhana untuk pengulangan dan penandaan; berkas per surah lebih hemat jumlah file. **[usulan: per ayat untuk MVP]**
- Pemutar berjalan sebagai foreground service media agar tetap hidup saat layar mati, dengan kontrol di notifikasi.
- Unduhan per surah/juz ke penyimpanan internal aplikasi; streaming langsung hanya bila sumber audio mengizinkan dan pengguna memilihnya **[usulan]**.

## 7. Pengingat dan tugas latar

- WorkManager untuk pengingat setoran/muraja'ah harian dan pengecekan jadwal; notifikasi lokal, tanpa server push.
- Tidak ada akun dan tidak ada sinkronisasi cloud pada MVP **[usulan]**; ekspor/impor berkas adalah jalan cadangan memindahkan data.

## 8. Pengujian

- Unit test untuk `domain/tasmi` (pencocokan: benar, terlewat, tertukar, pengulangan, berhenti lama) dan `domain/murajaah` (kekuatan hafalan, antrean).
- Uji data: pemetaan halaman–ayat dicek silang terhadap mushaf standar (jumlah halaman, ayat pertama/terakhir tiap halaman).
- Uji perangkat lemah: waktu buka mushaf, latensi penandaan tasmi', pemakaian baterai.
- Uji akurasi STT dengan rekaman bacaan nyata berbagai kecepatan dan gaya (tartil, tadwir, hadr) sebelum menjanjikan fitur ke pengguna.

## 9. Yang menunggu keputusan/riset

1. Model STT Arab lokal: kandidat, ukuran, runtime, akurasi, lisensi. (Riset terpisah; penentu ukuran APK dan minSdk.)
2. Sumber data Quran/terjemahan/tafsir/audio + lisensi.
3. **[menunggu referensi]** Flow layar dari hasil bedah aplikasi referensi untuk disesuaikan.
4. Bundel model di APK vs unduh saat pertama tasmi'.
5. Media3 ExoPlayer vs MediaPlayer, tergantung anggaran ukuran APK.
