import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';

/// Membuka quran.db baca-saja.
///
/// Aset dibundel disalin sekali ke direktori basis data aplikasi dengan nama
/// yang memuat versi, lalu dibuka read-only lewat [DatabaseFactory] sehingga
/// bisa diuji dengan sqflite_common_ffi.
class QuranDatabase {
  QuranDatabase({
    this.factory,
    AssetBundle? bundle,
    Future<String> Function()? directoryProvider,
    this.asset = AppConstants.quranDbAsset,
    this.version = AppConstants.quranDbVersion,
  }) : _bundle = bundle ?? rootBundle,
       _directoryProvider = directoryProvider ?? getDatabasesPath;

  final DatabaseFactory? factory;

  DatabaseFactory get _resolvedFactory => factory ?? databaseFactory;
  final AssetBundle _bundle;
  final Future<String> Function() _directoryProvider;
  final String asset;
  final String version;

  Database? _db;
  Future<Database>? _opening;

  Future<Database> get database async {
    final open = _db;
    if (open != null) return open;
    final opening = _opening ??= _open();
    try {
      return await opening;
    } catch (_) {
      // Jangan menyimpan future gagal; percobaan berikutnya boleh membuka ulang.
      if (identical(_opening, opening)) _opening = null;
      rethrow;
    }
  }

  Future<String> get path async {
    final dir = await _directoryProvider();
    await Directory(dir).create(recursive: true);
    return p.join(dir, 'quran-$version.db');
  }

  Future<Database> _open() async {
    final file = await path;
    if (!await File(file).exists()) {
      final data = await _bundle.load(asset);
      await File(file).writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );
    }
    final db = await _resolvedFactory.openDatabase(
      file,
      options: OpenDatabaseOptions(readOnly: true, singleInstance: true),
    );
    _db = db;
    return db;
  }

  Future<void> close() async {
    final db = _db;
    _db = null;
    _opening = null;
    await db?.close();
  }
}
