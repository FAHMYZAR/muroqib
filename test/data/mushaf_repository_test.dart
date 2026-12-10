import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muroqib/core/constants/app_constants.dart';
import 'package:muroqib/data/database/quran_database.dart';
import 'package:muroqib/data/repositories/mushaf_repository.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDir;
  late QuranDatabase database;
  late MushafRepository repository;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('muroqib_quran_test_');
    // Salin aset ke lokasi versi agar pembukaan tidak bergantung pada rootBundle.
    final source = File(p.join('assets', 'quran', 'quran.db'));
    await source.copy(
      p.join(tempDir.path, 'quran-${AppConstants.quranDbVersion}.db'),
    );
    database = QuranDatabase(
      factory: databaseFactoryFfi,
      directoryProvider: () async => tempDir.path,
    );
    repository = MushafRepository(database);
  });

  tearDown(() async {
    await database.close();
    await tempDir.delete(recursive: true);
  });

  test('halaman 1 berisi Al-Fatihah lengkap dari quran.db', () async {
    final halaman = await repository.halaman(1);
    expect(halaman.nomor, 1);
    expect(halaman.juz, 1);
    expect(halaman.ayat, hasLength(7));
    expect(halaman.ayat.first.surah, 1);
    expect(halaman.ayat.first.nomorAyat, 1);
    expect(halaman.ayat.last.nomorAyat, 7);
    expect(halaman.surah.single.namaLatin, 'Al-Faatiha');
    expect(halaman.surahDimulai, {1});
  });

  test('halaman 604 adalah halaman terakhir dan surah 114', () async {
    final halaman = await repository.halaman(604);
    expect(halaman.nomor, 604);
    expect(halaman.ayat, isNotEmpty);
    expect(halaman.ayat.last.surah, 114);
    expect(halaman.ayat.last.nomorAyat, 6);
  });

  test('halaman 2 memuat awal Al-Baqarah', () async {
    final halaman = await repository.halaman(2);
    expect(halaman.ayat.first.surah, 2);
    expect(halaman.ayat.first.nomorAyat, 1);
    expect(halaman.surahDimulai, contains(2));
  });

  test('detail ayat menyertakan terjemahan dan tafsir', () async {
    final halaman = await repository.halaman(1);
    final detail = await repository.detailAyat(halaman.ayat.first.id);
    expect(detail.terjemahan, isNotEmpty);
    expect(detail.tafsir, isNotEmpty);
  });

  test('pencarian memakai teks tanpa harakat', () async {
    final hasil = await repository.cari('الرحمن');
    expect(hasil, isNotEmpty);
  });

  test('halaman di luar rentang ditolak', () async {
    expect(() => repository.halaman(0), throwsRangeError);
    expect(() => repository.halaman(605), throwsRangeError);
  });
}
