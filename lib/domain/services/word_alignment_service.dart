import '../models/tasmi.dart';
import 'arabic_normalizer.dart';

/// Menyelaraskan kata target mushaf dengan kata hasil pengenalan suara.
///
/// Model ASR kecil sering salah harakat/ortografi, jadi penyelarasan memakai
/// edit distance pada urutan kata dan ambang kemiripan yang condong memaafkan.
/// Hasil "salah" tidak boleh dipakai untuk vonis tajwid; ia hanya penanda
/// perhatian.
class WordAlignmentService {
  const WordAlignmentService({
    this.ambangRagu = 0.55,
    this.ambangSalah = 0.3,
    this.biayaSubstitusi = 0.8,
  });

  final double ambangRagu;
  final double ambangSalah;
  final double biayaSubstitusi;

  HasilTasmi selaraskan({
    required List<KataTarget> target,
    required String teksDikenali,
    required Duration durasi,
  }) {
    final dikenali = ArabicNormalizer.words(teksDikenali);
    final targetNormal = [
      for (final kata in target) ArabicNormalizer.normalize(kata.teks),
    ];

    // DP global alignment: baris target, kolom ucapan.
    final n = targetNormal.length;
    final m = dikenali.length;
    final cost = List<List<double>>.generate(
      n + 1,
      (_) => List<double>.filled(m + 1, 0),
    );
    for (var i = 1; i <= n; i++) {
      cost[i][0] = cost[i - 1][0] + 1;
    }
    for (var j = 1; j <= m; j++) {
      cost[0][j] = cost[0][j - 1] + 1;
    }
    for (var i = 1; i <= n; i++) {
      for (var j = 1; j <= m; j++) {
        final mirip = ArabicNormalizer.similarity(
          targetNormal[i - 1],
          dikenali[j - 1],
        );
        final substitusi =
            (mirip >= ambangSalah ? biayaSubstitusi : 1.2) + (1 - mirip) * 0.4;
        final hapus = cost[i - 1][j] + 1;
        final tambah = cost[i][j - 1] + 1;
        final ganti = cost[i - 1][j - 1] + substitusi;
        cost[i][j] = _min3(hapus, tambah, ganti);
      }
    }

    final hasil = <KataTersemak>[];
    final tambahan = <String>[];
    var i = n;
    var j = m;
    while (i > 0 || j > 0) {
      if (i > 0 &&
          j > 0 &&
          (cost[i][j] -
                      cost[i - 1][j - 1] -
                      _subCost(targetNormal[i - 1], dikenali[j - 1]))
                  .abs() <
              1e-9) {
        final kemiripan = ArabicNormalizer.similarity(
          targetNormal[i - 1],
          dikenali[j - 1],
        );
        final status = kemiripan >= 0.999
            ? StatusKata.benar
            : kemiripan >= ambangRagu
            ? StatusKata.ragu
            : StatusKata.salah;
        hasil.add(
          KataTersemak(
            target: target[i - 1],
            status: status,
            terucap: dikenali[j - 1],
            kemiripan: kemiripan,
          ),
        );
        i--;
        j--;
      } else if (i > 0 && (j == 0 || cost[i][j] - cost[i - 1][j] - 1 < 1e-9)) {
        hasil.add(
          KataTersemak(target: target[i - 1], status: StatusKata.terlewat),
        );
        i--;
      } else {
        tambahan.add(dikenali[j - 1]);
        j--;
      }
    }

    return HasilTasmi(
      kata: hasil.reversed.toList(growable: false),
      teksDikenali: teksDikenali,
      durasi: durasi,
      tambahan: tambahan.reversed.toList(growable: false),
    );
  }

  double _subCost(String target, String ucapan) {
    final mirip = ArabicNormalizer.similarity(target, ucapan);
    return (mirip >= ambangSalah ? biayaSubstitusi : 1.2) + (1 - mirip) * 0.4;
  }

  static double _min3(double a, double b, double c) {
    var m = a < b ? a : b;
    if (c < m) m = c;
    return m;
  }
}
