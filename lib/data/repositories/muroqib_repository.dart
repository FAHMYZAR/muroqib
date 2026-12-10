import 'dart:math' as math;

import 'package:sqflite/sqflite.dart';

import '../database/muroqib_database.dart';
import '../../domain/models/tasmi.dart';

class PosisiBacaan {
  const PosisiBacaan({
    required this.halaman,
    required this.ayatId,
    required this.diubahPada,
  });

  final int halaman;
  final int? ayatId;
  final DateTime diubahPada;
}

class RingkasanSesi {
  const RingkasanSesi({
    required this.id,
    required this.jenis,
    required this.ayatAwalId,
    required this.ayatAkhirId,
    required this.mulaiPada,
    required this.selesaiPada,
    required this.skor,
    required this.jumlahKata,
    required this.kataBenar,
    required this.kataSalah,
    required this.kataTerlewat,
  });

  final int id;
  final String jenis;
  final int ayatAwalId;
  final int ayatAkhirId;
  final DateTime mulaiPada;
  final DateTime? selesaiPada;
  final double? skor;
  final int? jumlahKata;
  final int? kataBenar;
  final int? kataSalah;
  final int? kataTerlewat;
}

class Penanda {
  const Penanda({
    required this.id,
    required this.ayatId,
    required this.halaman,
    required this.dibuatPada,
    this.catatan,
  });

  final int id;
  final int ayatId;
  final int halaman;
  final String? catatan;
  final DateTime dibuatPada;
}

class JadwalMurajaah {
  const JadwalMurajaah({
    required this.id,
    required this.ayatId,
    required this.jatuhTempo,
    required this.alasan,
  });

  final int id;
  final int ayatId;
  final DateTime jatuhTempo;
  final String alasan;
}

/// Penyimpanan data pengguna: posisi, sesi, kesalahan, jadwal, pengaturan.
class MuroqibRepository {
  MuroqibRepository(this._database);

  final MuroqibDatabase _database;

  Future<void> simpanPosisi({required int halaman, int? ayatId}) async {
    final db = await _database.database;
    await db.insert('posisi_bacaan', {
      'id': 1,
      'halaman': halaman,
      'ayat_id': ayatId,
      'diubah_pada': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<PosisiBacaan?> posisiTerakhir() async {
    final db = await _database.database;
    final rows = await db.query('posisi_bacaan', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;
    final row = rows.first;
    return PosisiBacaan(
      halaman: row['halaman'] as int,
      ayatId: row['ayat_id'] as int?,
      diubahPada: DateTime.fromMillisecondsSinceEpoch(
        row['diubah_pada'] as int,
      ),
    );
  }

  Future<int> tambahPenanda({
    required int ayatId,
    required int halaman,
    String? catatan,
  }) async {
    final db = await _database.database;
    return db.insert('penanda', {
      'ayat_id': ayatId,
      'halaman': halaman,
      'catatan': catatan,
      'dibuat_pada': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<Penanda>> daftarPenanda() async {
    final db = await _database.database;
    final rows = await db.query('penanda', orderBy: 'dibuat_pada DESC');
    return rows
        .map(
          (row) => Penanda(
            id: row['id'] as int,
            ayatId: row['ayat_id'] as int,
            halaman: row['halaman'] as int,
            catatan: row['catatan'] as String?,
            dibuatPada: DateTime.fromMillisecondsSinceEpoch(
              row['dibuat_pada'] as int,
            ),
          ),
        )
        .toList(growable: false);
  }

  Future<void> hapusPenanda(int id) async {
    final db = await _database.database;
    await db.delete('penanda', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> mulaiSesi({
    required String jenis,
    required int ayatAwalId,
    required int ayatAkhirId,
    String modeTampilan = 'terbuka',
  }) async {
    final db = await _database.database;
    return db.insert('sesi', {
      'jenis': jenis,
      'ayat_awal_id': ayatAwalId,
      'ayat_akhir_id': ayatAkhirId,
      'mode_tampilan': modeTampilan,
      'mulai_pada': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Menyimpan hasil sesi, kesalahan per kata, lalu memperbarui kekuatan
  /// hafalan dan jadwal muraja'ah untuk setiap ayat yang tersentuh.
  Future<void> selesaikanSesi({
    required int sesiId,
    required HasilTasmi hasil,
  }) async {
    final db = await _database.database;
    final sekarang = DateTime.now();
    await db.transaction((txn) async {
      await txn.update(
        'sesi',
        {
          'selesai_pada': sekarang.millisecondsSinceEpoch,
          'durasi_detik': hasil.durasi.inSeconds,
          'jumlah_kata': hasil.jumlahKata,
          'kata_benar': hasil.jumlahBenar,
          'kata_salah': hasil.jumlahSalah,
          'kata_terlewat': hasil.jumlahTerlewat,
          'skor': hasil.skor,
        },
        where: 'id = ?',
        whereArgs: [sesiId],
      );

      for (final kata in hasil.kata.where((k) => k.bermasalah)) {
        await txn.insert('kesalahan', {
          'sesi_id': sesiId,
          'ayat_id': kata.target.ayatId,
          'posisi_kata': kata.target.urutanDiAyat,
          'jenis': switch (kata.status) {
            StatusKata.terlewat => 'terlewat',
            StatusKata.ragu => 'ragu',
            StatusKata.salah => 'salah',
            StatusKata.tambahan => 'tambahan',
            StatusKata.benar => 'benar',
          },
          'kata_target': kata.target.teks,
          'kata_terucap': kata.terucap,
          'terjadi_pada': sekarang.millisecondsSinceEpoch,
        });
      }

      final perAyat = <int, List<KataTersemak>>{};
      for (final kata in hasil.kata) {
        perAyat.putIfAbsent(kata.target.ayatId, () => []).add(kata);
      }

      for (final entry in perAyat.entries) {
        final ayatId = entry.key;
        final kataAyat = entry.value;
        final benar = kataAyat
            .where((k) => k.status == StatusKata.benar)
            .length;
        final ragu = kataAyat.where((k) => k.status == StatusKata.ragu).length;
        final salah = kataAyat
            .where((k) => k.status == StatusKata.salah)
            .length;
        final terlewat = kataAyat
            .where((k) => k.status == StatusKata.terlewat)
            .length;
        final skorAyat =
            ((benar + 0.5 * ragu + 0.2 * salah) /
                math.max(1, kataAyat.length)) *
            100;

        final rows = await txn.query(
          'kekuatan_hafalan',
          where: 'ayat_id = ?',
          whereArgs: [ayatId],
          limit: 1,
        );
        final lama = rows.isEmpty ? 0.0 : rows.first['kekuatan'] as double;
        final sesiLama = rows.isEmpty ? 0 : rows.first['total_sesi'] as int;
        final salahLama = rows.isEmpty
            ? 0
            : rows.first['total_kesalahan'] as int;

        final baru = (lama * 0.55 + (skorAyat / 100) * 0.45).clamp(0.0, 1.0);
        final intervalHari = _intervalHari(baru);
        await txn.insert('kekuatan_hafalan', {
          'ayat_id': ayatId,
          'skor_terakhir': skorAyat,
          'kekuatan': baru,
          'total_sesi': sesiLama + 1,
          'total_kesalahan': salahLama + ragu + salah + terlewat,
          'terakhir_disetor': sekarang.millisecondsSinceEpoch,
          'jatuh_tempo': sekarang
              .add(Duration(days: intervalHari))
              .millisecondsSinceEpoch,
        }, conflictAlgorithm: ConflictAlgorithm.replace);

        final alasan = ragu + salah + terlewat > 0
            ? 'Ada ${ragu + salah + terlewat} kata perlu diperbaiki'
            : 'Jadwal ulang agar hafalan melekat';
        await txn.insert('jadwal_murajaah', {
          'ayat_id': ayatId,
          'jatuh_tempo': sekarang
              .add(Duration(days: intervalHari))
              .millisecondsSinceEpoch,
          'alasan': alasan,
        });
      }
    });
  }

  static int _intervalHari(double kekuatan) {
    if (kekuatan < 0.35) return 1;
    if (kekuatan < 0.55) return 2;
    if (kekuatan < 0.7) return 4;
    if (kekuatan < 0.85) return 7;
    return 14;
  }

  Future<List<RingkasanSesi>> riwayatSesi({int limit = 20}) async {
    final db = await _database.database;
    final rows = await db.query(
      'sesi',
      orderBy: 'mulai_pada DESC',
      limit: limit,
    );
    return rows
        .map(
          (row) => RingkasanSesi(
            id: row['id'] as int,
            jenis: row['jenis'] as String,
            ayatAwalId: row['ayat_awal_id'] as int,
            ayatAkhirId: row['ayat_akhir_id'] as int,
            mulaiPada: DateTime.fromMillisecondsSinceEpoch(
              row['mulai_pada'] as int,
            ),
            selesaiPada: row['selesai_pada'] == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(
                    row['selesai_pada'] as int,
                  ),
            skor: (row['skor'] as num?)?.toDouble(),
            jumlahKata: row['jumlah_kata'] as int?,
            kataBenar: row['kata_benar'] as int?,
            kataSalah: row['kata_salah'] as int?,
            kataTerlewat: row['kata_terlewat'] as int?,
          ),
        )
        .toList(growable: false);
  }

  Future<List<JadwalMurajaah>> jadwalMurajaah({DateTime? sekarang}) async {
    final db = await _database.database;
    final batas = (sekarang ?? DateTime.now()).millisecondsSinceEpoch;
    final rows = await db.query(
      'jadwal_murajaah',
      where: 'selesai_pada IS NULL AND jatuh_tempo <= ?',
      whereArgs: [batas],
      orderBy: 'jatuh_tempo',
    );
    return rows
        .map(
          (row) => JadwalMurajaah(
            id: row['id'] as int,
            ayatId: row['ayat_id'] as int,
            jatuhTempo: DateTime.fromMillisecondsSinceEpoch(
              row['jatuh_tempo'] as int,
            ),
            alasan: row['alasan'] as String,
          ),
        )
        .toList(growable: false);
  }

  Future<List<JadwalMurajaah>> semuaJadwal({int limit = 50}) async {
    final db = await _database.database;
    final rows = await db.query(
      'jadwal_murajaah',
      where: 'selesai_pada IS NULL',
      orderBy: 'jatuh_tempo',
      limit: limit,
    );
    return rows
        .map(
          (row) => JadwalMurajaah(
            id: row['id'] as int,
            ayatId: row['ayat_id'] as int,
            jatuhTempo: DateTime.fromMillisecondsSinceEpoch(
              row['jatuh_tempo'] as int,
            ),
            alasan: row['alasan'] as String,
          ),
        )
        .toList(growable: false);
  }

  Future<void> selesaikanMurajaah(int jadwalId) async {
    final db = await _database.database;
    await db.update(
      'jadwal_murajaah',
      {'selesai_pada': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [jadwalId],
    );
  }

  Future<String?> pengaturan(String kunci) async {
    final db = await _database.database;
    final rows = await db.query(
      'pengaturan',
      where: 'kunci = ?',
      whereArgs: [kunci],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['nilai'] as String;
  }

  Future<void> setPengaturan(String kunci, String nilai) async {
    final db = await _database.database;
    await db.insert('pengaturan', {
      'kunci': kunci,
      'nilai': nilai,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
