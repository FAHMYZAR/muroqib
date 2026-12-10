/// Satu kata dalam mushaf, terhubung ke ayat dan halaman.
class Kata {
  const Kata({
    required this.id,
    required this.ayatId,
    required this.urutanDiAyat,
    required this.urutanGlobal,
    required this.teks,
    required this.teksPolos,
    required this.halaman,
    this.baris,
    this.jenis = 'kata',
  });

  final int id;
  final int ayatId;
  final int urutanDiAyat;
  final int urutanGlobal;
  final String teks;
  final String teksPolos;
  final int halaman;
  final int? baris;
  final String jenis;

  bool get akhirAyat => jenis == 'akhir_ayat';
}
