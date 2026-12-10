import 'package:flutter_test/flutter_test.dart';
import 'package:muroqib/domain/models/tasmi.dart';
import 'package:muroqib/domain/services/arabic_normalizer.dart';
import 'package:muroqib/domain/services/word_alignment_service.dart';

void main() {
  test('normalizer menyamakan harakat dan variasi alif', () {
    expect(
      ArabicNormalizer.normalize('ٱلرَّحْمَٰنِ'),
      ArabicNormalizer.normalize('الرحمن'),
    );
  });

  test('alignment menandai kata cocok dan terlewat', () {
    const target = [
      KataTarget(
        kataId: 1,
        ayatId: 1,
        surah: 1,
        nomorAyat: 1,
        urutanDiAyat: 0,
        teks: 'بِسْمِ',
      ),
      KataTarget(
        kataId: 2,
        ayatId: 1,
        surah: 1,
        nomorAyat: 1,
        urutanDiAyat: 1,
        teks: 'ٱللَّهِ',
      ),
    ];
    final hasil = const WordAlignmentService().selaraskan(
      target: target,
      teksDikenali: 'بسم',
      durasi: Duration(seconds: 1),
    );
    expect(hasil.jumlahBenar, 1);
    expect(hasil.jumlahTerlewat, 1);
  });
}
