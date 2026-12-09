# Arsitektur Flutter Muroqib — OOP, Foldering Rapi

Keputusan fahmy: Flutter, model AI diunduh saat pertama tasmi', UI/UX orisinal, aset padanan terbuka atau buatan sendiri.

## Struktur folder
lib/
  main.dart
  app/            MuroqibApp, routing, tema
  core/           konstanta, util, error, ekstensi
  data/
    database/     quran.db baca-saja, muroqib.db pengguna
    repositories/ MushafRepository, AudioRepository, HafalanRepository
    sources/      teks Tanzil, layout QUL, audio CDN, unduhan model
  domain/
    models/       Ayat, Kata, SesiSetoran, Kesalahan, JadwalMurajaah
    services/     PencocokKata, PenjadwalMurajaah, PenghitungKekuatan
    usecases/     MulaiSetoran, NilaiBacaan, SelesaikanMurajaah
  features/
    beranda/      presentation, widgets, controller
    mushaf/       reader, highlight kata, arti margin
    audio/        pemutar murottal, timing kata
    tasmi/        mic, STT lokal sherpa-onnx, koreksi, unduh model
    murajaah/     jadwal beralasan, backlog, uji hafalan
    pengaturan/
  shared/
    widgets/      komponen UI bersama
    assets/       svg ornamen/ikon buatan sendiri, sfx sintesis

## Aturan OOP
- Satu kelas satu tanggung jawab; repository menyembunyikan sumber data, service memegang aturan domain, controller memegang keadaan layar, widget hanya menampilkan.
- Dependency mengalir presentation -> domain -> data; domain tidak tahu Flutter.
- Pencocokan kata: normalisasi Arab, alignment edit-distance berjendela berjangkar posisi terakhir, status ragu kuning, vonis hanya dari hasil final segmen. Ambang condong memaafkan untuk menekan false alarm.
- STT lokal di belakang antarmuka MesinTasmi supaya model bisa diganti tanpa menyentuh UI.
- Database pengguna lokal penuh, tanpa akun di MVP; rekaman suara tidak dikirim ke server.
- Unduhan model/audio/font gaya lain: progres, checksum, bisa dibatalkan, gagal tidak mengunci fitur lain.

## Build
- Target Android dulu, package com.muroqib.ai.
- Build di lime bila toolchain memungkinkan, atau GitHub Actions; repo FAHMYZAR/muroqib adalah sumber kebenaran, lime adalah tempat kerja.
