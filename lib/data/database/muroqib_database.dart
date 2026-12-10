import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Database data pengguna. Terpisah dari quran.db supaya update teks Quran
/// tidak pernah menimpa riwayat hafalan, penanda, atau pengaturan.
class MuroqibDatabase {
  MuroqibDatabase({
    this.factory,
    Future<String> Function()? directoryProvider,
    this.namaBerkas = 'muroqib.db',
  }) : _directoryProvider = directoryProvider ?? getDatabasesPath;

  final DatabaseFactory? factory;
  final Future<String> Function() _directoryProvider;
  final String namaBerkas;
  Database? _db;
  Future<Database>? _opening;

  static const versiSkema = 2;

  Future<Database> get database async {
    final open = _db;
    if (open != null) return open;
    final opening = _opening ??= _open();
    try {
      return await opening;
    } catch (_) {
      if (identical(_opening, opening)) _opening = null;
      rethrow;
    }
  }

  Future<Database> _open() async {
    final directory = await _directoryProvider();
    await Directory(directory).create(recursive: true);
    final path = p.join(directory, namaBerkas);
    final db = await (factory ?? databaseFactory).openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: versiSkema,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
    _db = db;
    return db;
  }

  Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE posisi_bacaan (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        halaman INTEGER NOT NULL,
        ayat_id INTEGER,
        diubah_pada INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE penanda (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ayat_id INTEGER NOT NULL,
        halaman INTEGER NOT NULL,
        catatan TEXT,
        dibuat_pada INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE sesi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        jenis TEXT NOT NULL,
        ayat_awal_id INTEGER NOT NULL,
        ayat_akhir_id INTEGER NOT NULL,
        mode_tampilan TEXT NOT NULL DEFAULT 'terbuka',
        mulai_pada INTEGER NOT NULL,
        selesai_pada INTEGER,
        durasi_detik INTEGER,
        jumlah_kata INTEGER,
        kata_benar INTEGER,
        kata_salah INTEGER,
        kata_terlewat INTEGER,
        jumlah_petunjuk INTEGER NOT NULL DEFAULT 0,
        skor REAL
      )
    ''');
    batch.execute('CREATE INDEX idx_sesi_mulai ON sesi(mulai_pada)');
    batch.execute('''
      CREATE TABLE kesalahan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sesi_id INTEGER NOT NULL REFERENCES sesi(id) ON DELETE CASCADE,
        ayat_id INTEGER NOT NULL,
        posisi_kata INTEGER,
        jenis TEXT NOT NULL,
        kata_target TEXT,
        kata_terucap TEXT,
        terjadi_pada INTEGER NOT NULL
      )
    ''');
    batch.execute('CREATE INDEX idx_kesalahan_ayat ON kesalahan(ayat_id)');
    batch.execute('CREATE INDEX idx_kesalahan_sesi ON kesalahan(sesi_id)');
    batch.execute('''
      CREATE TABLE kekuatan_hafalan (
        ayat_id INTEGER PRIMARY KEY,
        skor_terakhir REAL,
        kekuatan REAL NOT NULL DEFAULT 0,
        total_sesi INTEGER NOT NULL DEFAULT 0,
        total_kesalahan INTEGER NOT NULL DEFAULT 0,
        terakhir_disetor INTEGER,
        jatuh_tempo INTEGER
      )
    ''');
    batch.execute(
      'CREATE INDEX idx_kekuatan_tempo ON kekuatan_hafalan(jatuh_tempo)',
    );
    batch.execute('''
      CREATE TABLE target_hafalan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        ayat_awal_id INTEGER NOT NULL,
        ayat_akhir_id INTEGER NOT NULL,
        target_per_hari INTEGER,
        dibuat_pada INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE jadwal_murajaah (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ayat_id INTEGER NOT NULL,
        jatuh_tempo INTEGER NOT NULL,
        alasan TEXT NOT NULL,
        selesai_pada INTEGER
      )
    ''');
    batch.execute(
      'CREATE INDEX idx_jadwal_tempo ON jadwal_murajaah(jatuh_tempo)',
    );
    batch.execute('''
      CREATE TABLE unduhan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        jenis TEXT NOT NULL,
        kunci TEXT NOT NULL,
        ukuran INTEGER,
        checksum TEXT,
        status TEXT NOT NULL,
        diperbarui_pada INTEGER NOT NULL,
        UNIQUE (jenis, kunci)
      )
    ''');
    batch.execute('''
      CREATE TABLE pengaturan (
        kunci TEXT PRIMARY KEY,
        nilai TEXT NOT NULL
      )
    ''');
    await batch.commit(noResult: true);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Versi 2: jejak unduhan dan pengaturan ditambahkan tanpa menghapus data.
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS unduhan (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          jenis TEXT NOT NULL,
          kunci TEXT NOT NULL,
          ukuran INTEGER,
          checksum TEXT,
          status TEXT NOT NULL,
          diperbarui_pada INTEGER NOT NULL,
          UNIQUE (jenis, kunci)
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS pengaturan (
          kunci TEXT PRIMARY KEY,
          nilai TEXT NOT NULL
        )
      ''');
    }
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
    _opening = null;
  }
}
