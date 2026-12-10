import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_constants.dart';

class ModelDownloadProgress {
  const ModelDownloadProgress({
    required this.file,
    required this.fileIndex,
    required this.fileCount,
    required this.received,
    required this.total,
  });

  final String file;
  final int fileIndex;
  final int fileCount;
  final int received;
  final int total;

  double? get fileFraction => total > 0 ? received / total : null;
  double get overallFraction =>
      ((fileIndex - 1) + (fileFraction ?? 0)) / fileCount;
}

class ModelDownloadException implements Exception {
  const ModelDownloadException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Mengunduh model tasmi' ke storage privat aplikasi dan memverifikasi setiap
/// berkas sebelum mengganti berkas lama. Model tidak pernah dibundel di APK.
class ModelDownloadRepository {
  ModelDownloadRepository({
    http.Client? client,
    Future<Directory> Function()? directoryProvider,
    this.baseUrl = _defaultBaseUrl,
  }) : _client = client ?? http.Client(),
       _directoryProvider = directoryProvider ?? getApplicationSupportDirectory;

  static const _defaultBaseUrl =
      'https://raw.githubusercontent.com/FAHMYZAR/muroqib/main/models/quran-asr-tiny';

  static const files = <_ModelFile>[
    _ModelFile(
      'model.int8.onnx',
      '58de6db034bb4f6516b3bc1c68e7a0ac4e77abffe603a550ee87b39dcd0c7ac6',
    ),
    _ModelFile(
      'tokens.txt',
      '75b53814499cee84a07c7b7a318524d30bcaf84273c0f8b28a04176023e8c74f',
    ),
    _ModelFile(
      'spelling.json',
      '7adff00aa1d4b0413a3a89f898117682a22639624b3666121f6de785e0fb346a',
    ),
  ];

  final http.Client _client;
  final Future<Directory> Function() _directoryProvider;
  final String baseUrl;
  bool _cancelled = false;

  Future<Directory> get modelDirectory async {
    final root = await _directoryProvider();
    final directory = Directory(p.join(root.path, AppConstants.modelFolder));
    await directory.create(recursive: true);
    return directory;
  }

  Future<bool> isInstalled() async {
    final directory = await modelDirectory;
    for (final file in files) {
      final target = File(p.join(directory.path, file.name));
      if (!await target.exists() || await _sha256(target) != file.sha256) {
        return false;
      }
    }
    return true;
  }

  Future<void> download({
    void Function(ModelDownloadProgress progress)? onProgress,
  }) async {
    _cancelled = false;
    final directory = await modelDirectory;
    for (var i = 0; i < files.length; i++) {
      if (_cancelled) throw const ModelDownloadException('Unduhan dibatalkan.');
      await _downloadFile(files[i], directory, i + 1, onProgress);
    }
  }

  void cancel() {
    // Stream akan dihentikan pada chunk berikutnya; client tetap hidup agar
    // pengguna dapat mencoba ulang tanpa membuat repository baru.
    _cancelled = true;
  }

  Future<void> deleteInstalled() async {
    final directory = await modelDirectory;
    if (await directory.exists()) await directory.delete(recursive: true);
  }

  Future<void> _downloadFile(
    _ModelFile model,
    Directory directory,
    int index,
    void Function(ModelDownloadProgress progress)? onProgress,
  ) async {
    final temporary = File(p.join(directory.path, '${model.name}.part'));
    final target = File(p.join(directory.path, model.name));
    final request = http.Request('GET', Uri.parse('$baseUrl/${model.name}'));
    late http.StreamedResponse response;
    try {
      response = await _client.send(request);
    } catch (error) {
      throw ModelDownloadException('Gagal mengunduh ${model.name}: $error');
    }
    if (response.statusCode != 200) {
      throw ModelDownloadException(
        'Server mengembalikan HTTP ${response.statusCode} untuk ${model.name}.',
      );
    }

    var received = 0;
    final sink = temporary.openWrite();
    try {
      await for (final chunk in response.stream) {
        if (_cancelled) {
          throw const ModelDownloadException('Unduhan dibatalkan.');
        }
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(
          ModelDownloadProgress(
            file: model.name,
            fileIndex: index,
            fileCount: files.length,
            received: received,
            total: response.contentLength ?? 0,
          ),
        );
      }
    } finally {
      await sink.close();
    }

    final digest = await _sha256(temporary);
    if (digest != model.sha256) {
      try {
        await temporary.delete();
      } on FileSystemException {
        // Berkas sementara boleh sudah hilang setelah pembatalan.
      }
      throw ModelDownloadException(
        'Checksum ${model.name} tidak cocok. Unduhan ditolak.',
      );
    }
    if (await target.exists()) await target.delete();
    await temporary.rename(target.path);
  }

  static Future<String> _sha256(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }
}

class _ModelFile {
  const _ModelFile(this.name, this.sha256);
  final String name;
  final String sha256;
}
