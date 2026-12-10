import 'ayat.dart';
import 'surah.dart';

/// Isi satu halaman mushaf: ayat berurutan dan surah yang muncul di dalamnya.
class HalamanMushaf {
  const HalamanMushaf({
    required this.nomor,
    required this.juz,
    required this.ayat,
    required this.surah,
  });

  final int nomor;
  final int juz;
  final List<Ayat> ayat;

  /// Surah-surah yang memiliki ayat pada halaman ini, urut nomor.
  final List<Surah> surah;

  bool get kosong => ayat.isEmpty;

  /// Nomor surah yang dimulai tepat di halaman ini (untuk judul besar).
  Set<int> get surahDimulai {
    final result = <int>{};
    for (final a in ayat) {
      if (a.nomorAyat == 1) result.add(a.surah);
    }
    return result;
  }
}
