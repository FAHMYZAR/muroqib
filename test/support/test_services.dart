import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:muroqib/app/app_services.dart';
import 'package:muroqib/core/constants/app_constants.dart';
import 'package:muroqib/data/database/muroqib_database.dart';
import 'package:muroqib/data/database/quran_database.dart';
import 'package:muroqib/data/repositories/model_download_repository.dart';
import 'package:muroqib/data/repositories/muroqib_repository.dart';
import 'package:muroqib/data/repositories/mushaf_repository.dart';
import 'package:muroqib/data/repositories/tasmi_recognizer.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class TestServices {
  TestServices({
    required this.services,
    required this.directory,
    required this.quranDatabase,
    required this.userDatabase,
  });

  final AppServices services;
  final Directory directory;
  final QuranDatabase quranDatabase;
  final MuroqibDatabase userDatabase;

  Future<void> dispose() async {
    await quranDatabase.close();
    await userDatabase.close();
    await directory.delete(recursive: true);
  }
}

Future<TestServices> buildTestServices() async {
  sqfliteFfiInit();
  final directory = await Directory.systemTemp.createTemp('muroqib_services_');
  final quranDir = Directory(p.join(directory.path, 'quran'))
    ..createSync(recursive: true);
  await File(p.join('assets', 'quran', 'quran.db'))
      .copy(p.join(quranDir.path, 'quran-${AppConstants.quranDbVersion}.db'));

  final quranDatabase = QuranDatabase(
    factory: databaseFactoryFfi,
    directoryProvider: () async => quranDir.path,
  );
  final userDatabase = MuroqibDatabase(
    factory: databaseFactoryFfi,
    directoryProvider: () async => directory.path,
  );
  final models = ModelDownloadRepository(
    client: http.Client(),
    directoryProvider: () async => directory,
  );
  return TestServices(
    directory: directory,
    quranDatabase: quranDatabase,
    userDatabase: userDatabase,
    services: AppServices(
      mushaf: MushafRepository(quranDatabase),
      user: MuroqibRepository(userDatabase),
      models: models,
      recognizer: TasmiRecognizer(models),
    ),
  );
}
