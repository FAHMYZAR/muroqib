# Model Tasmi' Muroqib

Model ringan gratis: **Abdou/quran-asr-tiny**, Conformer-CTC 16M parameter, int8 ONNX **18.850.806 byte (18,9 MB)**, lisensi **MIT** (lihat `LICENSE`). Sumber: https://huggingface.co/Abdou/quran-asr-tiny

Benchmark penulis: WER keseluruhan 7,08%, rekaman HP biasa 18,34%, EveryAyah 1,83%. Angka HP adalah alasan ambang semakan harus condong memaafkan dan wajib spike rekaman Indonesia.

## File di folder ini
- `model.int8.onnx` — model sherpa-onnx, antarmuka zipformer CTC, fbank 80 dimensi 16 kHz.
- `tokens.txt` — token sherpa-onnx.
- `spelling.json` — tabel ejaan Utsmani ke ejaan standar.
- `LICENSE` — MIT, copyright Abdou.

## Cara aplikasi mengambilnya dari git
Saat pertama masuk tasmi', aplikasi mengunduh dari repo ini, bukan membundel model di APK:

- https://raw.githubusercontent.com/FAHMYZAR/muroqib/main/models/quran-asr-tiny/model.int8.onnx
- https://raw.githubusercontent.com/FAHMYZAR/muroqib/main/models/quran-asr-tiny/tokens.txt
- https://raw.githubusercontent.com/FAHMYZAR/muroqib/main/models/quran-asr-tiny/spelling.json

Unduh dengan indikator progres, bisa dibatalkan, simpan di penyimpanan lokal aplikasi. Verifikasi sha256 sebelum dipakai:

```
58de6db034bb4f6516b3bc1c68e7a0ac4e77abffe603a550ee87b39dcd0c7ac6  model.int8.onnx
75b53814499cee84a07c7b7a318524d30bcaf84273c0f8b28a04176023e8c74f  tokens.txt
7adff00aa1d4b0413a3a89f898117682a22639624b3666121f6de785e0fb346a  spelling.json
```

Checksum tidak cocok berarti unduh ulang, jangan load model. Sesudah terunduh dan terverifikasi, tasmi' jalan offline penuh. Gagal unduh tidak mengunci fitur lain.

Cadangan lebih akurat: quran-asr-small 36,1 MB MIT, WER lebih rendah, untuk opsi unduhan model besar. Model fonem streaming fase lanjut hanya bila lisensinya cocok dengan full free open source.
