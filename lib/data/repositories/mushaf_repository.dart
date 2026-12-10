import '../database/quran_database.dart';
import '../../domain/models/ayat.dart';
import '../../domain/models/detail_ayat.dart';
import '../../domain/models/halaman_mushaf.dart';
import '../../domain/models/kata.dart';
import '../../domain/models/surah.dart';
import '../../domain/models/tasmi.dart';

/// Akses baca ke quran.db: surah, halaman mushaf, ayat, kata, terjemahan, tafsir.
class MushafRepository {
  MushafRepository(this._database);

  final QuranDatabase _database;

  static const jumlahHalaman = 604;
  static const jumlahSurah = 114;

  Future<List<Surah>> semuaSurah() async {
    final db = await _database.database;
    final rows = await db.query('surah', orderBy: 'nomor');
    return rows.map(_surahDariBaris).toList(growable: false);
  }

  Future<HalamanMushaf> halaman(int nomor) async {
    if (nomor < 1 || nomor > jumlahHalaman) {
      throw RangeError.range(nomor, 1, jumlahHalaman, 'nomor');
    }
    final db = await _database.database;
    final ayatRows = await db.query(
      'ayat',
      where: 'halaman = ?',
      whereArgs: [nomor],
      orderBy: 'ayat_id',
    );
    final ayat = ayatRows.map(_ayatDariBaris).toList(growable: false);
    final surahNomor = ayat.map((a) => a.surah).toSet().toList()..sort();
    final surah = <Surah>[];
    if (surahNomor.isNotEmpty) {
      final rows = await db.query(
        'surah',
        where: 'nomor IN (${List.filled(surahNomor.length, '?').join(',')})',
        whereArgs: surahNomor,
        orderBy: 'nomor',
      );
      surah.addAll(rows.map(_surahDariBaris));
    }
    return HalamanMushaf(
      nomor: nomor,
      juz: ayat.isEmpty ? 0 : ayat.first.juz,
      ayat: ayat,
      surah: surah,
    );
  }

  Future<List<Ayat>> ayatSurah(int nomorSurah) async {
    final db = await _database.database;
    final rows = await db.query(
      'ayat',
      where: 'surah = ?',
      whereArgs: [nomorSurah],
      orderBy: 'nomor_ayat',
    );
    return rows.map(_ayatDariBaris).toList(growable: false);
  }

  Future<Ayat?> ayat(int ayatId) async {
    final db = await _database.database;
    final rows = await db.query(
      'ayat',
      where: 'ayat_id = ?',
      whereArgs: [ayatId],
      limit: 1,
    );
    return rows.isEmpty ? null : _ayatDariBaris(rows.first);
  }

  Future<DetailAyat> detailAyat(int ayatId) async {
    final db = await _database.database;
    final terjemahanRows = await db.query(
      'terjemahan',
      where: 'ayat_id = ?',
      whereArgs: [ayatId],
      orderBy: 'sumber',
      limit: 1,
    );
    final tafsirRows = await db.query(
      'tafsir',
      where: 'ayat_id = ?',
      whereArgs: [ayatId],
      orderBy: 'sumber',
      limit: 1,
    );
    return DetailAyat(
      terjemahan: terjemahanRows.isEmpty
          ? ''
          : terjemahanRows.first['teks'] as String,
      tafsir: tafsirRows.isEmpty ? '' : tafsirRows.first['teks'] as String,
      sumberTerjemahan: terjemahanRows.isEmpty
          ? null
          : terjemahanRows.first['sumber'] as String,
      sumberTafsir: tafsirRows.isEmpty
          ? null
          : tafsirRows.first['sumber'] as String,
    );
  }

  Future<List<Kata>> kataAyat(int ayatId) async {
    final db = await _database.database;
    final rows = await db.query(
      'kata',
      where: 'ayat_id = ?',
      whereArgs: [ayatId],
      orderBy: 'urutan_di_ayat',
    );
    return rows.map(_kataDariBaris).toList(growable: false);
  }

  Future<List<Kata>> kataHalaman(int halaman) async {
    final db = await _database.database;
    final rows = await db.query(
      'kata',
      where: 'halaman = ?',
      whereArgs: [halaman],
      orderBy: 'id',
    );
    return rows.map(_kataDariBaris).toList(growable: false);
  }

  /// Target kata untuk sesi tasmi' pada rentang ayat global inklusif.
  Future<List<KataTarget>> targetTasmi({
    required int ayatAwalId,
    required int ayatAkhirId,
  }) async {
    if (ayatAwalId > ayatAkhirId) {
      throw ArgumentError('Ayat awal harus <= ayat akhir.');
    }
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''
      SELECT k.id, k.ayat_id, k.urutan_di_ayat, k.teks,
             a.surah, a.nomor_ayat
      FROM kata k JOIN ayat a ON a.ayat_id = k.ayat_id
      WHERE k.ayat_id BETWEEN ? AND ? AND k.jenis = 'kata'
      ORDER BY k.ayat_id, k.urutan_di_ayat
    ''',
      [ayatAwalId, ayatAkhirId],
    );
    return rows
        .map(
          (row) => KataTarget(
            kataId: row['id'] as int,
            ayatId: row['ayat_id'] as int,
            surah: row['surah'] as int,
            nomorAyat: row['nomor_ayat'] as int,
            urutanDiAyat: row['urutan_di_ayat'] as int,
            teks: row['teks'] as String,
          ),
        )
        .toList(growable: false);
  }

  /// Pencarian sederhana pada teks tanpa harakat.
  Future<List<Ayat>> cari(String kueri, {int batas = 50}) async {
    final bersih = kueri.trim();
    if (bersih.isEmpty) return const [];
    final db = await _database.database;
    final rows = await db.query(
      'ayat',
      where: 'teks_polos LIKE ?',
      whereArgs: ['%$bersih%'],
      orderBy: 'ayat_id',
      limit: batas,
    );
    return rows.map(_ayatDariBaris).toList(growable: false);
  }

  Future<Surah?> surah(int nomor) async {
    final db = await _database.database;
    final rows = await db.query(
      'surah',
      where: 'nomor = ?',
      whereArgs: [nomor],
      limit: 1,
    );
    return rows.isEmpty ? null : _surahDariBaris(rows.first);
  }

  static Surah _surahDariBaris(Map<String, Object?> row) => Surah(
    nomor: row['nomor'] as int,
    namaArab: row['nama_arab'] as String,
    namaLatin: row['nama_latin'] as String,
    artiNama: (row['arti_nama'] as String?) ?? '',
    jumlahAyat: row['jumlah_ayat'] as int,
    tempatTurun: (row['tempat_turun'] as String?) ?? '',
    halamanAwal: row['halaman_awal'] as int,
  );

  static Ayat _ayatDariBaris(Map<String, Object?> row) => Ayat(
    id: row['ayat_id'] as int,
    surah: row['surah'] as int,
    nomorAyat: row['nomor_ayat'] as int,
    teksArab: row['teks_arab'] as String,
    teksPolos: row['teks_polos'] as String,
    halaman: row['halaman'] as int,
    juz: row['juz'] as int,
    hizb: row['hizb'] as int?,
  );

  static Kata _kataDariBaris(Map<String, Object?> row) => Kata(
    id: row['id'] as int,
    ayatId: row['ayat_id'] as int,
    urutanDiAyat: row['urutan_di_ayat'] as int,
    urutanGlobal: row['urutan_global'] as int,
    teks: row['teks'] as String,
    teksPolos: row['teks_polos'] as String,
    halaman: row['halaman'] as int,
    baris: row['baris'] as int?,
    jenis: row['jenis'] as String? ?? 'kata',
  );
}
