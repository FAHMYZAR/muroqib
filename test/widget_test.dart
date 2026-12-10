// ignore_for_file: deprecated_member_use
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:muroqib/app/app_services.dart';
import 'package:muroqib/data/database/muroqib_database.dart';
import 'package:muroqib/data/database/quran_database.dart';
import 'package:muroqib/data/repositories/model_download_repository.dart';
import 'package:muroqib/data/repositories/muroqib_repository.dart';
import 'package:muroqib/data/repositories/mushaf_repository.dart';
import 'package:muroqib/data/repositories/tasmi_recognizer.dart';
import 'package:muroqib/domain/models/ayat.dart';
import 'package:muroqib/domain/models/halaman_mushaf.dart';
import 'package:muroqib/domain/models/surah.dart';
import 'package:muroqib/main.dart';

class _FakeMushaf extends MushafRepository {
  _FakeMushaf() : super(QuranDatabase());

  @override
  Future<List<Surah>> semuaSurah() async => const [];

  @override
  Future<HalamanMushaf> halaman(int nomor) async =>
      HalamanMushaf(nomor: nomor, juz: 1, ayat: const [], surah: const []);

  @override
  Future<List<Ayat>> ayatSurah(int nomorSurah) async => const [];

  @override
  Future<Ayat?> ayat(int ayatId) async => null;
}

class _FakeUser extends MuroqibRepository {
  _FakeUser() : super(MuroqibDatabase());

  @override
  Future<PosisiBacaan?> posisiTerakhir() async => null;

  @override
  Future<List<RingkasanSesi>> riwayatSesi({int limit = 20}) async => const [];

  @override
  Future<List<JadwalMurajaah>> jadwalMurajaah({DateTime? sekarang}) async =>
      const [];
}

class _FakeModels extends ModelDownloadRepository {
  _FakeModels() : super(directoryProvider: () async => Directory.systemTemp);

  @override
  Future<bool> isInstalled() async => false;
}

void main() {
  testWidgets('Muroqib membuka empat bagian utama', (tester) async {
    final models = _FakeModels();
    final services = AppServices(
      mushaf: _FakeMushaf(),
      user: _FakeUser(),
      models: models,
      recognizer: TasmiRecognizer(models),
    );
    await tester.pumpWidget(MuroqibApp(services: services));

    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Mushaf'), findsWidgets);
    expect(find.text('Setoran'), findsWidgets);
    expect(find.text("Muraja'ah"), findsWidgets);

    await tester.tap(find.text('Setoran').last);
    await tester.pump();
    expect(find.textContaining('Siapkan model quran-asr-tiny'), findsOneWidget);
  });
}
