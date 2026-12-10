/// Konstanta global Muroqib.
abstract final class AppConstants {
  static const appName = 'Muroqib';
  static const quranDbAsset = 'assets/quran/quran.db';

  /// Potongan sha256 quran.db; dipakai sebagai versi berkas salinan lokal
  /// sehingga basis data baru tidak tertimpa berkas lama.
  static const quranDbVersion = '937fa816';

  /// Model tasmi' (quran-asr-tiny) diunduh saat pertama dipakai.
  static const modelName = 'quran-asr-tiny';
  static const modelFolder = 'quran-asr-tiny';
}
