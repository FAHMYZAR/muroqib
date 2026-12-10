/// Satu ayat beserta lokasinya di mushaf.
class Ayat {
  const Ayat({
    required this.id,
    required this.surah,
    required this.nomorAyat,
    required this.teksArab,
    required this.teksPolos,
    required this.halaman,
    required this.juz,
    this.hizb,
  });

  final int id;
  final int surah;
  final int nomorAyat;
  final String teksArab;

  /// Teks tanpa harakat, untuk pencarian dan pencocokan.
  final String teksPolos;
  final int halaman;
  final int juz;
  final int? hizb;
}
