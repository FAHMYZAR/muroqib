# Terjemahan dan Tafsir Indonesia dari GitHub

Keputusan pemilik: pakai dataset yang sudah dibagikan di GitHub, sertakan lisensinya.

## Sumber terpilih
**renomureza/quran-api-id** — https://github.com/renomureza/quran-api-id
- Isi: terjemahan Indonesia, tafsir Kemenag versi panjang dan pendek, tafsir Quraish Shihab, tafsir Al-Jalalain, metadata surah, audio per ayat 6 qari.
- Sumber datanya menurut README repo: Al-Qur'an Kemenag untuk nama surah, terjemahan, tafsir Kemenag; Al Quran Cloud untuk metadata/audio; Tanzil untuk Quraish Shihab dan Al-Jalalain; Al-Quran-ID-API untuk deskripsi surah.
- Lisensi repo: **MIT**, copyright R.M. Reza 2021. Teks lisensi lengkap di bawah, wajib ikut di repo dan layar atribusi aplikasi.
- Cara ambil untuk agen pembuat APK: buka folder `data` di repo itu, ambil file JSON hasil gabungannya (`quran.json`), verifikasi 114 surah dan 6.236 ayat, petakan ke tabel `terjemahan` dan `tafsir` di `DATABASE_BLUEPRINT.md`, catat checksum sumber. Jangan mengambil kode API-nya, cukup datanya.

## Cadangan
- **risan/quran-json** — terjemahan Indonesia Kemenag dari Tanzil, lisensi CC-BY-SA 4.0, atribusi dan share-alike wajib.
- **equran.id API v2** — terjemahan dan tafsir Indonesia, untuk tampilan online.
- **API Qur'an Kemenag LPMQ** — jalur resmi, draf konfirmasi di `KEMENAG_LICENSE_REQUEST.md`, tetap dikejar untuk rilis resmi.

## Catatan jujur lisensi
Lisensi MIT repo dataset mengizinkan memakai dan menyebarkan ulang isi repo itu dengan menyertakan copyright dan izinnya. Itu izin dari pengumpul dataset. Hak atas karya asal terjemahan/tafsir Kemenag tetap pada LPMQ, jadi atribusi sumber asal tetap ditulis dan konfirmasi resmi tetap dikejar. Di aplikasi tulis: "Terjemahan dan tafsir: Kementerian Agama RI melalui dataset renomureza/quran-api-id (MIT)".

## Lisensi MIT renomureza/quran-api-id

MIT License

Copyright (c) 2021 R.M. Reza

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE USE OR OTHER DEALINGS IN THE SOFTWARE.
