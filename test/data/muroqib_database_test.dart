import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muroqib/data/database/muroqib_database.dart';
import 'package:muroqib/data/repositories/muroqib_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory directory;
  late MuroqibDatabase database;
  late MuroqibRepository repository;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('muroqib_user_test_');
    database = MuroqibDatabase(
      factory: databaseFactoryFfi,
      directoryProvider: () async => directory.path,
    );
    repository = MuroqibRepository(database);
  });

  tearDown(() async {
    await database.close();
    await directory.delete(recursive: true);
  });

  test('posisi bacaan bertahan dan database punya schema pengguna', () async {
    await repository.simpanPosisi(halaman: 12, ayatId: 100);
    final posisi = await repository.posisiTerakhir();
    expect(posisi?.halaman, 12);
    expect(posisi?.ayatId, 100);
    final db = await database.database;
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table'",
    );
    final names = tables.map((row) => row['name']).toSet();
    expect(
      names,
      containsAll([
        'sesi',
        'kesalahan',
        'kekuatan_hafalan',
        'jadwal_murajaah',
        'pengaturan',
      ]),
    );
  });
}
