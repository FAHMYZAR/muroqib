/// Kata yang menjadi target bacaan dalam satu sesi tasmi'.
class KataTarget {
  const KataTarget({
    required this.kataId,
    required this.ayatId,
    required this.surah,
    required this.nomorAyat,
    required this.urutanDiAyat,
    required this.teks,
  });

  final int kataId;
  final int ayatId;
  final int surah;
  final int nomorAyat;
  final int urutanDiAyat;
  final String teks;

  String get lokasi => '$surah:$nomorAyat';
}

enum StatusKata { benar, ragu, salah, terlewat, tambahan }

extension StatusKataLabel on StatusKata {
  String get label => switch (this) {
    StatusKata.benar => 'Benar',
    StatusKata.ragu => 'Ragu',
    StatusKata.salah => 'Salah',
    StatusKata.terlewat => 'Terlewat',
    StatusKata.tambahan => 'Tambahan',
  };
}

/// Hasil penyelarasan satu kata target dengan ucapan yang dikenali.
class KataTersemak {
  const KataTersemak({
    required this.target,
    required this.status,
    this.terucap,
    this.kemiripan = 0,
  });

  final KataTarget target;
  final StatusKata status;
  final String? terucap;
  final double kemiripan;

  bool get bermasalah => status != StatusKata.benar;
}

/// Ringkasan penyelarasan seluruh sesi.
class HasilTasmi {
  const HasilTasmi({
    required this.kata,
    required this.teksDikenali,
    required this.durasi,
    this.tambahan = const [],
  });

  final List<KataTersemak> kata;
  final String teksDikenali;
  final Duration durasi;
  final List<String> tambahan;

  int get jumlahKata => kata.length;
  int get jumlahBenar => kata.where((k) => k.status == StatusKata.benar).length;
  int get jumlahRagu => kata.where((k) => k.status == StatusKata.ragu).length;
  int get jumlahSalah => kata.where((k) => k.status == StatusKata.salah).length;
  int get jumlahTerlewat =>
      kata.where((k) => k.status == StatusKata.terlewat).length;
  int get jumlahMasalah =>
      jumlahRagu + jumlahSalah + jumlahTerlewat + tambahan.length;

  /// Skor 0..100 yang condong memaafkan, sesuai keterbatasan model kecil.
  double get skor {
    if (kata.isEmpty) return 0;
    final nilai =
        (jumlahBenar + 0.5 * jumlahRagu + 0.2 * jumlahSalah) / kata.length;
    final penaltiTambahan = tambahan.isEmpty
        ? 0.0
        : (tambahan.length / (kata.length + tambahan.length)) * 0.2;
    return ((nilai - penaltiTambahan).clamp(0.0, 1.0) * 100);
  }

  /// Ayat yang perlu diulang: semua ayat dengan kata bermasalah.
  Set<int> get ayatPerluDiulang =>
      kata.where((k) => k.bermasalah).map((k) => k.target.ayatId).toSet();
}
