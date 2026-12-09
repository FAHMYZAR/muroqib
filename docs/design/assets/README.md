# Aset Orisinal Muroqib

Semua aset di folder ini dibuat sendiri untuk Muroqib (open source, full free). Hasil REA atas aplikasi referensi hanya dipakai sebagai inventaris kategori objek; tidak ada aset, ikon, warna khas, atau susunan UI referensi yang disalin. Kategori yang di referensi berupa font mushaf per halaman, ikon font, SFX, dan ilustrasi, di Muroqib diganti: font mushaf teks berlisensi OFL, ikon SVG garis buatan sendiri, ornamen vektor buatan sendiri, SFX sintesis sendiri.

## Warna
Token warna ada di `colors.json`. Palet: majelis dan mushaf kertas.

| Token | Hex | Pakai untuk |
|---|---|---|
| kremKertas | #F7F1E3 | latar utama |
| kremDalam | #EFE4CC | permukaan kartu |
| tintaHijau | #1E4634 | warna utama, ikon, judul |
| hijauDaun | #2E6B4F | aksi utama |
| hijauMuda | #7FB069 | aksen positif |
| cokelatKayu | #6B4F2E | teks sekunder hangat, pembatas |
| emasTipis | #C9A227 | aksen ornamen, penanda |
| emasLembut | #E3C878 | isian ornamen |
| merahSemakan | #B3402A | kesalahan bacaan |
| kuningRagu | #D9A404 | kata ragu |
| tintaTeks | #22302A | teks utama |
| teksRedup | #6E7A70 | teks pendukung |
| malamLatar | #10231B | latar mode malam |
| malamPermukaan | #183528 | kartu mode malam |
| malamTeks | #EDE6D6 | teks mode malam |

## SVG (svg/)
- `logo-muroqib.svg` — mushaf terbuka dengan titik emas mata semakan.
- `ornamen-pembatas.svg` — garis dan belah ketupat emas untuk pemisah bab/bagian.
- `pola-bintang.svg` — ubin ornamen bintang delapan sederhana.
- Ikon garis 48x48: `ikon-beranda`, `ikon-mushaf`, `ikon-mic`, `ikon-murajaah`, `ikon-pembatas`, `ikon-putar`, `ikon-jeda`, `ikon-cari`, `ikon-semakan` (benar), `ikon-ragu`, `ikon-salah`, `ikon-pengaturan`, `ikon-target`.

Ikon memakai stroke tintaHijau 2.5, ujung membulat, tanpa isian kecuali penanda emas. Di aplikasi, warna stroke diganti token tema (terang/malam).

## Belum dibuat
- SFX sintesis (benar, ragu, selesai sesi) — dibuat dengan sintesis nada lembut, bukan sampel.
- Ilustrasi beranda dan onboarding — vektor orisinal menyusul.
- Font: pakai font mushaf teks OFL dan Plus Jakarta Sans OFL, tidak dibundel di folder ini.
