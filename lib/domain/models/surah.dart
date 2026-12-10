/// Satu surah dalam mushaf.
class Surah {
  const Surah({
    required this.nomor,
    required this.namaArab,
    required this.namaLatin,
    required this.artiNama,
    required this.jumlahAyat,
    required this.tempatTurun,
    required this.halamanAwal,
  });

  final int nomor;
  final String namaArab;
  final String namaLatin;
  final String artiNama;
  final int jumlahAyat;
  final String tempatTurun;
  final int halamanAwal;
}
