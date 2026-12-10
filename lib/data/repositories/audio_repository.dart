import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Metadata qari. Audio tidak dibundel; diputar dari CDN sumber atau dari
/// cache unduhan atas permintaan pengguna.
class Qari {
  const Qari({
    required this.id,
    required this.nama,
    required this.edition,
    this.bitrate = 128,
  });

  final String id;
  final String nama;
  final String edition;
  final int bitrate;
}

const daftarQari = [
  Qari(id: 'alafasy', nama: 'Mishary Alafasy', edition: 'ar.alafasy'),
  Qari(id: 'husary', nama: 'Mahmoud Al-Husary', edition: 'ar.husary'),
  Qari(id: 'minshawi', nama: 'Al-Minshawi', edition: 'ar.minshawi'),
  Qari(
    id: 'sudais',
    nama: 'Abdurrahman As-Sudais',
    edition: 'ar.abdurrahmaansudais',
  ),
];

class AudioUnduhan {
  const AudioUnduhan({
    required this.ayahId,
    required this.file,
    required this.bytes,
  });

  final int ayahId;
  final File file;
  final int bytes;
}

/// Sumber audio per ayat dari Islamic Network CDN, dengan cache lokal privat.
class AudioRepository {
  AudioRepository({
    http.Client? client,
    Future<Directory> Function()? directoryProvider,
  }) : _client = client ?? http.Client(),
       _directoryProvider = directoryProvider ?? getApplicationSupportDirectory;

  final http.Client _client;
  final Future<Directory> Function() _directoryProvider;
  final _cancelled = <int>{};

  Uri urlAyah({required Qari qari, required int ayahId}) => Uri.parse(
    'https://cdn.islamic.network/quran/audio/${qari.bitrate}/${qari.edition}/$ayahId.mp3',
  );

  Future<Directory> _folder(Qari qari) async {
    final base = await _directoryProvider();
    final folder = Directory(p.join(base.path, 'audio', qari.id));
    await folder.create(recursive: true);
    return folder;
  }

  Future<File> fileLokal({required Qari qari, required int ayahId}) async {
    final folder = await _folder(qari);
    return File(p.join(folder.path, '$ayahId.mp3'));
  }

  Future<bool> tersedia({required Qari qari, required int ayahId}) async =>
      (await fileLokal(qari: qari, ayahId: ayahId)).exists();

  void batalkanUnduhan(int ayahId) => _cancelled.add(ayahId);

  /// Mengunduh satu ayat ke cache. Berkas baru dipakai setelah unduhan utuh.
  Future<AudioUnduhan> unduh({
    required Qari qari,
    required int ayahId,
    void Function(double fraction)? onProgress,
  }) async {
    _cancelled.remove(ayahId);
    final target = await fileLokal(qari: qari, ayahId: ayahId);
    if (await target.exists()) {
      return AudioUnduhan(
        ayahId: ayahId,
        file: target,
        bytes: await target.length(),
      );
    }
    final request = http.Request('GET', urlAyah(qari: qari, ayahId: ayahId));
    final response = await _client.send(request);
    if (response.statusCode != 200) {
      throw AudioException(
        'Audio tidak dapat diunduh (HTTP ${response.statusCode}).',
      );
    }
    final total = response.contentLength ?? 0;
    final part = File('${target.path}.part');
    final sink = part.openWrite();
    var received = 0;
    try {
      await for (final chunk in response.stream) {
        if (_cancelled.contains(ayahId)) {
          throw const AudioException('Unduhan dibatalkan.');
        }
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) onProgress?.call(received / total);
      }
      await sink.flush();
    } finally {
      await sink.close();
    }
    if (_cancelled.remove(ayahId)) {
      if (await part.exists()) await part.delete();
      throw const AudioException('Unduhan dibatalkan.');
    }
    if (total > 0 && received != total) {
      if (await part.exists()) await part.delete();
      throw const AudioException('Unduhan tidak lengkap. Coba lagi.');
    }
    await part.rename(target.path);
    onProgress?.call(1);
    return AudioUnduhan(ayahId: ayahId, file: target, bytes: received);
  }
}

class AudioException implements Exception {
  const AudioException(this.message);
  final String message;

  @override
  String toString() => message;
}
