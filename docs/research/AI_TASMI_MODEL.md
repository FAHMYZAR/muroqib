# Riset Model AI Tasmi' (STT On-Device untuk Setoran Hafalan)

Tanggal riset: 9 Desember 2026. Dokumen ini adalah bahan keputusan, bukan keputusan final.

Konvensi penulisan:

- **[Fakta]** = ada sumbernya, URL dicantumkan.
- **[Perkiraan]** = penilaian penulis dokumen ini, belum diukur di perangkat target. Semua angka RAM/CPU yang tidak bersumber masuk kategori ini dan wajib diverifikasi lewat spike di HP nyata sebelum dikunci.

## 1. Kebutuhan yang harus dipenuhi model

Dari README Muroqib, fitur tasmi' menuntut:

1. Pengguna membaca hafalan bahasa Arab dengan suara, AI menyemak **live** sambil mengikuti posisi ayat di mushaf.
2. Kesalahan ditandai: kata/ayat terlewat, kata tertukar, berhenti terlalu lama; ada petunjuk awal ayat berikutnya.
3. Model **ringan, jalan lokal di dalam APK Android, offline** (keinginan eksplisit fahmy), bukan API cloud.

Konsekuensi teknis yang sering luput:

- **[Perkiraan]** Tasmi' bukan transkripsi bebas. Teks yang diharapkan sudah diketahui persis (rentang ayat pilihan pengguna). Jadi masalahnya bukan "STT seakurat mungkin untuk bahasa Arab umum", melainkan "cukup akurat untuk memutuskan bacaan cocok atau menyimpang dari teks target". Ini jauh lebih ringan: model kecil khusus Qur'an + pencocokan toleran bisa mengalahkan model Arab umum yang besar.
- **[Perkiraan]** Latensi yang terasa "live" untuk mengikuti posisi ayat adalah sekitar 0,3–1,5 detik di belakang suara. Streaming sejati (partial result tiap ~300 ms) ideal, tapi decode per segmen pendek (per waqf/kalimat, 2–5 detik) masih bisa diterima untuk MVP asal penanda ayat bergerak meyakinkan.
- **[Perkiraan]** Kesalahan paling merusak kepercayaan bukan WER tinggi, melainkan **false alarm**: bacaan benar ditandai salah. Ambang keputusan harus condong memaafkan, dan UI tidak boleh menghukum hanya dari satu kata yang tidak dikenali model.

## 2. Kandidat mesin STT on-device

### 2.1 Ringkasan tabel

| Kandidat | Ukuran model | Lisensi | Streaming/partial | Android | Akurasi Arab/Qur'an yang dilaporkan |
|---|---|---|---|---|---|
| quran-asr-tiny (Abdou) via sherpa-onnx | 19 MB int8 | MIT (bobot+ kode) | Tidak, offline per segmen | Ya, sherpa-onnx AAR/Kotlin | WER 7,08% / CER 2,86% benchmark Quran-Lab (int8) |
| quran-asr-small (Abdou) via sherpa-onnx | 36 MB int8 | MIT | Tidak, offline per segmen | Ya, sherpa-onnx | WER 4,49% / CER 2,17% benchmark yang sama |
| tarteel-ai whisper-tiny-ar-quran | ~65–99 MB int8 ONNX | Apache-2.0 | Tidak (Whisper per segmen) | Ya, sherpa-onnx/whisper.cpp | WER 7,05% (evaluasi Tarteel, audio bersih) |
| tarteel-ai whisper-base-ar-quran | ~81–170 MB int8 ONNX | Apache-2.0 | Tidak | Ya, sherpa-onnx/whisper.cpp | WER 5,75% (evaluasi Tarteel) |
| zipformer_p-arabic-v3 (Quran-Lab) | ~73 MB int8 | **NPL (No-Profit), bukan bebas komersial** | Ya, streaming fonem | Ya, sherpa-onnx | WER 3,46% / CER 1,84% benchmark Quran-Lab (terbaik) |
| Muaalem (obadx) v3.2 / FastConformer | 876 MB int8 (v3.2); varian FastConformer lebih kecil | MIT (v3.2 lama) / QML 1.0 (rilis baru) | Sebagian (varian FastConformer streaming) | ONNX Runtime / LiteRT | PER ~1,94% di qdat_bench (fonem, bukan kata) |
| sherpa-onnx Zipformer multibahasa (termasuk Arab) | 341 MB | Apache-2.0 | Ya, streaming | Ya, AAR resmi | Tidak ada angka Qur'an; Arab umum |
| sherpa-onnx Moonshine base Arab | 143 MB | Moonshine Community License | Simulasi streaming per frasa | Ya | Tidak ada angka Qur'an |
| Vosk Arab (mgb2-0.4) | 318 MB | Apache-2.0 | Ya, streaming | Ya, vosk-api Android | WER 16,40% MGB-2 dev (siaran berita Arab) |
| Whisper tiny/base bawaan (bukan fine-tune Qur'an) | 75 / 142 MiB ggml | MIT | Tidak sejati (jendela geser) | Ya, whisper.cpp Android | WER Arab FLEURS: tiny 63,4%, base 48,8% |
| Android SpeechRecognizer bawaan | 0 MB (sistem) | Layanan Google/OEM | Partial result ya | Bawaan, tapi tidak terjamin offline/Arab | Tidak terukur untuk Qur'an |

### 2.2 Model khusus Qur'an kecil: quran-asr-tiny / small (rekomendasi utama MVP)

- **[Fakta]** `Abdou/quran-asr-tiny`: Conformer-CTC 16,4M parameter, **19 MB int8 ONNX**, format sherpa-onnx zipformer-CTC, lisensi **MIT untuk kode dan bobot** (data latih punya syaratnya sendiri). Output huruf Arab Utsmani tanpa harakat; ة dilipat ke ه, ى ke ي, hamzah dilipat. Dilatih dari EveryAyah (Hafs+Warsh), tarteel-ai/tlog (rekaman HP orang biasa), dan Iqra'Eval. Sumber: https://huggingface.co/Abdou/quran-asr-tiny
- **[Fakta]** Akurasi di benchmark Quran-Lab 600 klip: int8 WER 7,08% / CER 2,86%; khusus rekaman HP orang biasa (tlog_holdout) WER 18,34% / CER 5,81%; audio studio WER 1,83%. Penulisnya sendiri mencatat tumpang tindih data latih dengan sebagian benchmark; tanpa klip itu WER keseluruhan 8,87%. Sumber sama seperti di atas.
- **[Fakta]** Kecepatan yang dilaporkan: 2,1 jam audio benchmark ditranskrip dalam 31 detik di 4 thread CPU (int8) — jauh di atas realtime di desktop; angka HP belum dilaporkan. Sumber sama.
- **[Fakta]** Ada saudara lebih besar `quran-asr-small` 33M parameter, 36 MB int8, WER 4,49% / CER 2,17% di benchmark yang sama, MIT. Sumber: https://zenodo.org/records/23761691
- **[Fakta]** Model ini **offline recognizer** di sherpa-onnx (`OfflineRecognizer.from_zipformer_ctc`), bukan streaming: audio satu segmen dimasukkan, teks keluar. Kartu modelnya memberi contoh konfigurasi Android/iOS dengan library mobile sherpa-onnx standar. Sumber: https://huggingface.co/Abdou/quran-asr-tiny
- **[Fakta]** Keterbatasan yang diakui penulis: huruf saja tanpa harakat sehingga **tidak bisa menilai tajwid/harakat**; hanya bacaan Qur'an (ucapan lain dipaksa jadi huruf mirip Qur'an); rekaman HP paling sulit; anak-anak dan ruangan sangat bising kurang terwakili. Sumber sama.
- **[Perkiraan]** RAM saat jalan: model 19 MB + runtime ONNX/sherpa; total proses mungkin 80–200 MB. CPU: segmen 5 detik kemungkinan selesai <0,5 detik di HP menengah. Dua-duanya harus diukur di spike.
- **[Perkiraan]** Karena outputnya huruf Utsmani tanpa harakat dan sudah melipat ة/ى/hamzah, pencocokan ke teks target jadi sederhana: normalisasi target ke bentuk yang sama, lalu bandingkan. Ini keuntungan besar dibanding Whisper yang outputnya ejaan standar berharakat sebagian dan tidak konsisten.

### 2.3 Whisper fine-tune Qur'an dari Tarteel

- **[Fakta]** `tarteel-ai/whisper-tiny-ar-quran` WER 7,05% dan `tarteel-ai/whisper-base-ar-quran` WER 5,75% pada set evaluasi mereka; keduanya **Apache-2.0**. Sumber angka: kartu model turunan yang mengutip evaluasi Tarteel, mis. https://huggingface.co/rifartboy/mutqin-asr dan https://github.com/quran/quran_android/issues/3557
- **[Fakta]** Ekspor sherpa-onnx int8 yang sudah jadi tersedia: tiny ~99 MB, base ~153 MB (mutqin-asr); ada juga ekspor lain yang menyebut base ~81 MB. Perbedaan angka karena cara ekspor/kuantisasi. Sumber: https://huggingface.co/rifartboy/mutqin-asr dan https://huggingface.co/shahlarious/next-ayah-models
- **[Fakta]** Versi ggml untuk whisper.cpp juga ada (mis. base q5_1). Sumber: https://huggingface.co/koribeche/wird-asr-model
- **[Perkiraan]** Whisper bukan arsitektur streaming: ia memproses jendela audio (sampai 30 detik) lalu men-decode teks. Untuk tasmi' live harus diakali jendela geser/segmen per waqf, dan Whisper dikenal bisa berhalusinasi mengarang kelanjutan teks pada audio pendek/hening — berbahaya untuk penandaan kesalahan. Satu laporan pihak ketiga bahkan mencatat halusinasi frasa ekor pada ayat pendek untuk model base ini: https://huggingface.co/kaylazima/quranic-model
- **[Perkiraan]** Dibanding quran-asr-tiny: lebih besar 4–8x, lebih lambat, output ejaan tidak sekonsisten CTC huruf, tapi WER audio bersihnya mirip. Tidak ada alasan memilihnya sebagai MVP kecuali hasil uji di HP berkata lain.

### 2.4 zipformer_p-arabic-v3 (Quran-Lab) — paling akurat, lisensi mengikat

- **[Fakta]** Model streaming fonem 66M parameter, int8 ~73 MB, sherpa-onnx compatible, WER 3,46% / CER 1,84% di benchmark Quran-Lab — peringkat teratas, dan karena fonem (bukan kata) ia bisa menangkap kesalahan bacaan yang disembunyikan ASR kata biasa. Sumber: https://huggingface.co/Abdou/quran-asr-tiny (tabel benchmark) dan https://huggingface.co/Muno459/zipformer_p-quran
- **[Fakta]** Lisensinya **Quran-Lab No-Profit License (NPL, versi 1.2/1.3)**: model dan fitur yang digerakkannya tidak boleh dikenai biaya, tidak boleh di belakang iklan/paywall, turunan tetap di lisensi sama, aksesnya gated di Hugging Face. Sumber: https://huggingface.co/Quran-Lab/zipformer_p-arabic-v3/tree/main dan https://huggingface.co/Tidzo/darten-zipformer-quran
- **[Perkiraan]** Ini kandidat terbaik secara teknis untuk fase lanjut **hanya jika** Muroqib diputuskan gratis tanpa iklan selamanya dan fahmy menerima syarat NPL secara sadar. Keputusan itu milik fahmy, bukan teknis. Jangan jadikan fondasi MVP sebelum keputusan monetisasi jelas, karena mengganti model di tengah jalan berarti menulis ulang lapisan pencocokan fonem.

### 2.5 Muaalem (obadx) — jalur tajwid, bukan MVP

- **[Fakta]** Keluarga model fonem multi-level CTC untuk deteksi kesalahan pengucapan/tajwid (ghunnah, qalqalah, madd), paper arXiv:2509.00094, PER rata-rata 1,94% di qdat_bench (159 sampel kesalahan nyata). Sumber: https://antarctic-labs.com/tower-of-babel/library/arxiv-2509-00094
- **[Fakta]** Varian besar v3.2 (Wav2Vec2-BERT 606M) int8 Android-nya **876 MB** — terlalu besar untuk APK ringan; lisensi MIT untuk revisi lama itu. Sumber: https://huggingface.co/Abddar/muaalem-v3-2-int8-android-onnx
- **[Fakta]** Ada varian FastConformer streaming int8 yang jalan di browser via LiteRT, PER int8 ~5,8–6,0% di qdat, lisensi QML 1.0 (Apache-2.0 + syarat tambahan: pemberitahuan AI bukan pengganti guru, larangan iklan, jalur akses gratis). Sumber: https://huggingface.co/spaces/obadx/muaalem-fastconformer-base-v1-demo dan https://github.com/obadx/quran-muaalem/blob/main/LICENSE
- **[Perkiraan]** Ini arah yang benar untuk penilaian tajwid di fase jauh, tapi kompleksitas integrasi (preprocessing, kosakata fonem, logika umpan balik) dan syarat lisensinya membuatnya tidak cocok jadi MVP.

### 2.6 sherpa-onnx sebagai runtime (bukan model)

- **[Fakta]** sherpa-onnx mendukung ASR streaming dan non-streaming lokal di Android (arm64/arm32/x86), ada AAR Android dan API Kotlin/Java, lisensi Apache-2.0. Aplikasi nyata sudah memakainya untuk pengenalan streaming offline di HP. Sumber: https://pypi.org/project/sherpa-onnx/1.9.30/ dan https://github.com/olerast67/voice-teleprompter-android
- **[Fakta]** Model Arab umum yang tersedia di ekosistemnya antara lain Zipformer multibahasa termasuk Arab (341 MB, Apache-2.0, streaming) dan Moonshine base Arab (143 MB, Moonshine Community License, per frasa). Sumber: https://wmkeyboard.app/tools/sherpa/ dan https://k2-fsa.github.io/sherpa/onnx/moonshine/models-v2.html
- **[Perkiraan]** Untuk Muroqib, sherpa-onnx adalah pilihan runtime yang tepat: satu AAR bisa memuat model CTC Qur'an sekarang dan model streaming fonem nanti, tanpa ganti arsitektur aplikasi. Ukuran AAR + ONNX Runtime arm64 diperkirakan menambah puluhan MB ke APK; angka pastinya diukur saat spike (satu aplikasi melaporkan library sherpa-onnx ~50 MB: https://github.com/olerast67/voice-teleprompter-android).

### 2.7 Vosk Arab

- **[Fakta]** `vosk-model-ar-mgb2-0.4`: 318 MB, Apache-2.0, WER 16,40% di MGB-2 dev (bahasa Arab siaran). Model kecil Vosk umumnya ~50 MB dan butuh ~300 MB RAM, tapi untuk Arab tidak ada model kecil MSA resmi; yang kecil adalah Arab Tunisia 158 MB. Vosk menyediakan streaming API dan jalan di Android. Sumber: https://alphacephei.com/vosk/models.html dan https://pypi.org/project/vosk/0.3.32/
- **[Perkiraan]** Terlalu besar untuk akurasi Arab umum yang tidak dilatih bacaan Qur'an. Gugur.

### 2.8 Whisper tiny/base bawaan dan whisper.cpp

- **[Fakta]** Ukuran ggml: tiny 75 MiB (~273 MB RAM), base 142 MiB (~388 MB RAM); whisper.cpp mendukung Android dan kuantisasi integer. Sumber: https://github.com/ggml-org/whisper.cpp
- **[Fakta]** Akurasi Arab Whisper bawaan buruk di ukuran kecil: WER FLEURS Arab tiny 63,4%, base 48,8%, small 30,6% (paper Whisper). Sumber: https://murmurscribe.com/languages/arabic/
- **[Perkiraan]** Tanpa fine-tune Qur'an, tiny/base tidak layak menyemak hafalan. whisper.cpp hanya relevan sebagai kendaraan alternatif untuk model Tarteel di 2.3.

### 2.9 Android SpeechRecognizer bawaan

- **[Fakta]** API bawaan bisa partial result dan locale ar-SA, tetapi on-device-nya tidak terjamin ada di semua perangkat, kualitasnya lebih rendah, dan bisa diam-diam memakai server. Sumber: https://www.pixsterstudio.com/blogs-insights/android-default-speechrecognizer-vs-ml-kit-genai-speech-recognition
- **[Perkiraan]** Melanggar syarat offline dan konsistensi antar-HP. Hanya layak jadi fallback darurat, bukan fondasi.

### 2.10 wav2vec2/XLS-R fine-tune Qur'an lain

- **[Fakta]** Ekosistemnya ada (mis. FastConformer Qur'an 115M WER 5,41% benchmark Quran-Lab; berbagai fine-tune di Hugging Face), umumnya lebih besar dari quran-asr-small dengan akurasi sebanding atau lebih buruk, dan lisensinya beragam (CC-BY-4.0 sampai tidak jelas). Sumber: https://huggingface.co/Abdou/quran-asr-tiny (tabel) dan https://huggingface.co/mohammed/fastconformer-quran-ar/blob/main/README.md
- **[Perkiraan]** Tidak ada yang mengalahkan kombinasi ukuran+lisensi+akurasi quran-asr-tiny/small untuk MVP. Dicatat saja sebagai cadangan.

## 3. Strategi pencocokan bacaan vs teks ayat

### 3.1 Normalisasi teks Arab

Terapkan normalisasi yang sama ke teks target dan hasil STT, simpan juga bentuk aslinya untuk tampilan:

1. Buang harakat/tashkeel (fathah, dammah, kasrah, sukun, syaddah, tanwin) dan tanda waqf/annotasi mushaf untuk perbandingan tingkat kata. **[Perkiraan]** Harakat hanya dipakai lagi di fase tajwid.
2. Lipat varian huruf: أ إ آ ٱ → ا; ؤ → و; ئ → ي; ة → ه; ى → ي; buang tatweel (ـ) dan hamzah berdiri bebas bila model melipatnya. Ini meniru lipatan output quran-asr-tiny. **[Fakta]** model itu memang melipat ة→ه, ى→ي, dan dudukan hamzah: https://huggingface.co/Abdou/quran-asr-tiny
3. Samakan rasm: teks target Utsmani (الكتب, السموت) vs ejaan standar (الكتاب, السماوات) adalah sumber selisih sistematis. **[Fakta]** quran-asr-tiny menulis rasm Utsmani dan menyediakan tabel konversi 2.111 kata ke ejaan standar. **[Perkiraan]** Untuk Muroqib lebih bersih menormalisasi target ke rasm Utsmani huruf-saja, karena mushaf yang ditampilkan juga Utsmani.
4. Perlakukan basmalah dan isti'adzah sebagai token opsional di awal rentang, jangan dihitung kesalahan bila dibaca atau tidak.
5. Kata yang menyatu/terpisah (mis. يا أيها) ditangani di level karakter, bukan hanya kata: alignment dua tingkat (kata, lalu karakter di dalam kata yang tidak cocok).

### 3.2 Alignment live

- **[Perkiraan]** Inti mesin: dynamic programming edit distance (Levenshtein) antara urutan kata hasil STT yang tumbuh dan urutan kata target, dengan jendela pandang terbatas (mis. 30 kata ke depan dari posisi terakhir yang yakin) supaya murah dan tidak melompat ke ayat mirip di tempat lain. Ayat-ayat yang berulang persis di banyak tempat adalah alasan jendela harus berjangkar pada posisi terakhir, bukan pencarian global. **[Fakta]** masalah yang sama dicatat quran-asr-tiny: ayat identik di beberapa tempat diatasi dengan petunjuk posisi terdekat, menaikkan ketepatan retrieval 97% → 99,5%: https://huggingface.co/Abdou/quran-asr-tiny
- Operasi alignment dan maknanya untuk UI:
  - **Cocok**: kata target terkonfirmasi, penanda mushaf maju.
  - **Substitusi**: kata dibaca lain dari target. Tandai kata target, catat pasangan salahnya untuk memori hafalan.
  - **Hapus (terlewat)**: kata target tidak muncul. Baru dinyatakan setelah kata sesudahnya terkonfirmasi, supaya tidak false alarm saat STT terlambat.
  - **Sisipan**: kata ekstra (pengulangan, koreksi diri). Pengulangan kata yang sama untuk membetulkan diri jangan dihukum; ini perilaku normal orang menghafal.
- Skor kemiripan kata memakai edit distance karakter ternormalisasi, bukan kesamaan persis: kata yang beda satu huruf dari target dan tidak cocok dengan kata target lain di jendela dianggap "terbaca dengan ragu" (kuning), bukan salah (merah). **[Perkiraan]** Ambang awal: kemiripan ≥0,8 kuning-lolos, di bawah itu substitusi. Angka ini wajib dituning dari data uji sendiri.
- Kepercayaan bertingkat: hasil segmen yang belum final (partial) hanya menggerakkan penanda secara tentatif; pewarnaan kesalahan permanen hanya dari hasil final segmen. Ini mencegah UI berkedip dan vonis yang ditarik kembali.

### 3.3 Deteksi berhenti, terlewat, dan petunjuk

- VAD (mis. Silero VAD yang biasa dipaketkan sherpa-onnx) memotong segmen di jeda waqf dan mendeteksi diam. **[Perkiraan]** Ambang awal: diam >3 detik di tengah ayat = "berhenti", tawarkan petunjuk; diam di akhir ayat yang wajar jangan diganggu.
- Petunjuk bertahap seperti guru menyemak: pertama tampilkan/bunyikan kata berikutnya saja, bila masih diam tampilkan awal ayat berikutnya, terakhir tampilkan ayat penuh. Setiap petunjuk dicatat sebagai "dibantu" di riwayat, bukan "salah".
- Ayat terlewat dinyatakan bila alignment melompat melewati ≥1 ayat penuh dan kata-kata sesudahnya cocok berurutan; UI menandai rentang yang terlewat dan menawarkan kembali, bukan menghentikan sesi.
- Sesi tidak pernah terkunci oleh model: tombol "lanjut manual" dan ketuk ayat untuk memindah jangkar posisi selalu tersedia. **[Perkiraan]** Ini katup pengaman terpenting untuk kepercayaan pengguna.

### 3.4 Yang tidak dinilai di MVP

- Tajwid dan harakat: model huruf tidak bisa menilainya. **[Fakta]** keterbatasan ini diakui quran-asr-tiny. UI dan materi promosi tidak boleh mengklaim penilaian tajwid.
- Makhraj halus (mis. س vs ص yang tertukar mungkin tertangkap sebagai beda huruf; panjang madd tidak). Sampaikan apa adanya: Muroqib menyemak **kata dan urutan hafalan**, guru tetap untuk tajwid. Sikap ini juga sejalan dengan syarat lisensi model-model Qur'an lain yang mewajibkan pemberitahuan serupa.

## 4. Rekomendasi bertahap

### Tahap 0 — Spike pembuktian (sebelum komitmen)

1. Aplikasi uji kecil: sherpa-onnx AAR + quran-asr-tiny int8 (19 MB), rekam 16 kHz mono, decode per segmen VAD, tampilkan teks + latensi + RAM di 2–3 HP (termasuk HP kelas bawah).
2. Ukur: waktu decode per segmen 3–8 detik, RAM puncak, ukuran APK tambahan, perilaku di ruangan bising dan suara pelan.
3. Ulangi cepat dengan quran-asr-small (36 MB) untuk melihat tukar-tambah ukuran vs akurasi di suara Indonesia.

### Tahap 1 — MVP tasmi'

- Model: **quran-asr-tiny** (atau small bila spike menunjukkan HP target sanggup dan selisih akurasinya terasa). Lisensi MIT bersih untuk arah monetisasi apa pun.
- Runtime: sherpa-onnx, decode per segmen waqf + jendela geser pendek untuk penanda tentatif. **[Perkiraan]** Target latensi penanda <1,5 detik di belakang suara.
- Pencocokan: normalisasi 3.1 + alignment DP berjendela 3.2 + petunjuk bertahap 3.3.
- Model diunduh sekali saat fitur tasmi' pertama dibuka atau dibundel di APK; 19 MB cukup kecil untuk dibundel, keputusan mengikuti batas ukuran rilis. **[Perkiraan]** Bundel lebih sederhana dan benar-benar offline sejak install.

### Tahap 2 — Peningkatan akurasi dan rasa live

- Naik ke quran-asr-small, atau evaluasi ulang zipformer_p fonem **setelah** keputusan lisensi/monetisasi (NPL) diambil sadar.
- Partial result sejati bila pindah ke model streaming; penanda per kata yang lebih rapat.
- Tuning ambang dari data kesalahan nyata pengguna (dengan izin, tersimpan lokal): false alarm per sesi adalah metrik utama, bukan WER.

### Tahap 3 — Tajwid (jauh)

- Model fonem (Muaalem/Quran-Lab) untuk harakat, madd, ghunnah, qalqalah, dengan pemberitahuan "bukan pengganti guru" dan peninjauan lisensi (QML/NPL) sebelum integrasi.

## 5. Risiko terbesar dan cara mengujinya

1. **False alarm menghancurkan kepercayaan.** WER rekaman HP quran-asr-tiny 18,34% berarti kira-kira 1 dari 5–6 kata bisa meleset di kondisi HP biasa. **[Fakta]** angka dari kartu model. Mitigasi: pencocokan toleran, vonis hanya dari hasil final, status kuning untuk ragu, dan metrik rilis berupa false alarm per 100 kata bacaan benar.
2. **Aksen Indonesia dan pembaca pemula** belum tentu terwakili data latih (qori profesional + pengguna Tarteel global). Uji wajib: rekaman sukarelawan Indonesia membaca rentang yang sama, termasuk anak-anak dan bacaan tartil lambat.
3. **Noise dan gema ruangan** (masjid, kipas, suara orang lain). Uji dengan SNR terkontrol; augmentasi noise memang dipakai saat pelatihan model ini, tapi batasnya tetap ada.
4. **Ayat berulang dan mutasyabihat**: alignment bisa melompat ke ayat mirip. Mitigasi jendela berjangkar posisi terakhir.
5. **Lisensi**: MIT (quran-asr) dan Apache-2.0 (Tarteel, sherpa-onnx) aman; NPL/QML mengikat monetisasi dan iklan. Data latih di balik bobot MIT pun punya syarat sendiri, catat atribusi sesuai kartu model.
6. **Klaim berlebihan soal tajwid** adalah risiko produk dan adab sekaligus. Batasi klaim pada semakan kata/urutan.

### Dataset evaluasi yang bisa dipakai

- **[Fakta]** Benchmark Quran-Lab (600 klip: rekaman HP tlog_holdout, studio EveryAyah, QUL) dengan scorer resmi, akses gated dan hanya untuk riset/evaluasi: https://huggingface.co/datasets/Quran-Lab/quranic-asr-benchmark
- **[Fakta]** Dataset EveryAyah (rekaman per ayat banyak qori); lisensi rekaman individunya tidak terdokumentasi, sisanya CC BY 4.0, pakai dengan risiko sendiri: https://huggingface.co/datasets/tarteel-ai/everyayah
- **[Perkiraan]** Dataset internal Muroqib tetap yang paling menentukan: 20–50 sesi rekaman pembaca Indonesia dengan label kesalahan yang disengaja (kata diganti, ayat dilompati, berhenti lama) untuk mengukur deteksi kesalahan dan false alarm, bukan sekadar WER. Rekam dengan izin tertulis dan simpan lokal.

## 6. Kesimpulan

- **[Perkiraan]** MVP paling ringan yang realistis: **sherpa-onnx + quran-asr-tiny int8 (19 MB, MIT)**, decode per segmen VAD, alignment DP berjendela dengan normalisasi huruf Utsmani. Ini memenuhi syarat offline di dalam APK tanpa mengikat lisensi.
- Cadangan akurasi: quran-asr-small (36 MB, MIT) bila spike HP mendukung.
- zipformer_p-arabic-v3 dan Muaalem adalah jalur akurasi/tajwid fase lanjut, terhalang lisensi non-profit dan kompleksitas, bukan teknologi.
- Vosk Arab, Whisper bawaan kecil, dan SpeechRecognizer bawaan gugur untuk kebutuhan ini.
- Langkah berikutnya bukan memilih model final di atas kertas, melainkan spike Tahap 0 dan dataset uji Indonesia kecil; dua hal itu yang menentukan tiny vs small dan ambang vonis kesalahan.
