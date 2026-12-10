/// Terjemahan dan tafsir satu ayat untuk ditampilkan di panel bawah.
class DetailAyat {
  const DetailAyat({
    required this.terjemahan,
    required this.tafsir,
    this.sumberTerjemahan,
    this.sumberTafsir,
  });

  final String terjemahan;
  final String tafsir;
  final String? sumberTerjemahan;
  final String? sumberTafsir;

  bool get kosong => terjemahan.isEmpty && tafsir.isEmpty;
}
