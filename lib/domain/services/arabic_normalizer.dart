/// Normalisasi teks Arab untuk membandingkan hasil ASR dengan teks mushaf.
///
/// Harakat, tanda waqaf, dan variasi ortografi dibuang agar model kecil yang
/// keluarannya berbeda dari teks Utsmani tetap bisa diselaraskan. Teks tampil
/// tidak pernah diubah; normalisasi hanya dipakai untuk pencocokan.
abstract final class ArabicNormalizer {
  static const _harakat = {
    '\u0610', '\u0611', '\u0612', '\u0613', '\u0614', '\u0615', '\u0616',
    '\u0617', '\u0618', '\u0619', '\u061A', '\u064B', '\u064C', '\u064D',
    '\u064E', '\u064F', '\u0650', '\u0651', '\u0652', '\u0653', '\u0654',
    '\u0655', '\u0656', '\u0657', '\u0658', '\u0659', '\u065A', '\u065B',
    '\u065C', '\u065D', '\u065E', '\u065F', '\u0670', '\u06D6', '\u06D7',
    '\u06D8', '\u06D9', '\u06DA', '\u06DB', '\u06DC', '\u06DD', '\u06DE',
    '\u06DF', '\u06E0', '\u06E1', '\u06E2', '\u06E3', '\u06E4', '\u06E5',
    '\u06E6', '\u06E7', '\u06E8', '\u06E9', '\u06EA', '\u06EB', '\u06EC',
    '\u06ED', '\u0640', // tatweel
  };

  static String normalize(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      if (_harakat.contains(char)) continue;
      switch (rune) {
        case 0x0622: // آ
        case 0x0623: // أ
        case 0x0625: // إ
        case 0x0671: // ٱ
        case 0x0672:
        case 0x0673:
          buffer.write('ا');
        case 0x0649: // ى
        case 0x06CC: // ی
          buffer.write('ي');
        case 0x0629: // ة
          buffer.write('ه');
        case 0x0624: // ؤ
          buffer.write('و');
        case 0x0626: // ئ
          buffer.write('ي');
        case 0x0621: // ء
          continue;
        case 0x06E5: // small waw
        case 0x06E6: // small ya
          continue;
        case 0x06D9: // small high lam
        case 0x06DA:
          continue;
        default:
          if (_isPunctuation(rune)) {
            buffer.write(' ');
          } else {
            buffer.writeCharCode(rune);
          }
      }
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static List<String> words(String input) =>
      normalize(input)
          .split(' ')
          .where((word) => word.isNotEmpty)
          .toList(growable: false);

  static bool _isPunctuation(int rune) {
    // Tanda akhir ayat, waqaf, dan tanda baca umum.
    if (rune >= 0x0600 && rune <= 0x0605) return true;
    if (rune >= 0x06DE && rune <= 0x06E4) return true;
    if (rune == 0x06D4) return true;
    if (rune >= 0x2000 && rune <= 0x206F) return true;
    return const {
      0x06D4,
      0x061B,
      0x061F,
      0x060C,
      0x066A,
      0x066B,
      0x066C,
    }.contains(rune);
  }

  /// Jarak Levenshtein karakter untuk menilai kemiripan kata.
  static int editDistance(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    var previous = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 0; i < a.length; i++) {
      final current = List<int>.filled(b.length + 1, 0);
      current[0] = i + 1;
      for (var j = 0; j < b.length; j++) {
        final cost = a.codeUnitAt(i) == b.codeUnitAt(j) ? 0 : 1;
        final deletion = previous[j + 1] + 1;
        final insertion = current[j] + 1;
        final substitution = previous[j] + cost;
        current[j + 1] = _min3(deletion, insertion, substitution);
      }
      previous = current;
    }
    return previous.last;
  }

  static double similarity(String a, String b) {
    if (a == b) return 1;
    final longest = a.length > b.length ? a.length : b.length;
    if (longest == 0) return 1;
    return 1 - editDistance(a, b) / longest;
  }

  static int _min3(int a, int b, int c) {
    var m = a < b ? a : b;
    if (c < m) m = c;
    return m;
  }
}
