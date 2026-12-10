import 'dart:io';
import 'dart:typed_data';

import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'model_download_repository.dart';

class TasmiRecognizerException implements Exception {
  const TasmiRecognizerException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Adapter offline quran-asr-tiny. Model ini CTC non-streaming: setiap segmen
/// audio diproses setelah berhenti/tersegmentasi, bukan koreksi partial sejati.
class TasmiRecognizer {
  TasmiRecognizer(this._models);

  final ModelDownloadRepository _models;
  sherpa.OfflineRecognizer? _recognizer;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    if (!await _models.isInstalled()) {
      throw const TasmiRecognizerException(
        'Model belum siap. Unduh dan verifikasi model terlebih dahulu.',
      );
    }
    final directory = await _models.modelDirectory;
    final modelPath = '${directory.path}/model.int8.onnx';
    final tokensPath = '${directory.path}/tokens.txt';
    try {
      await sherpa.initBindingsAsync();
      _recognizer = await sherpa.OfflineRecognizer.createAsync(
        sherpa.OfflineRecognizerConfig(
          feat: const sherpa.FeatureConfig(sampleRate: 16000, featureDim: 80),
          model: sherpa.OfflineModelConfig(
            zipformerCtc: sherpa.OfflineZipformerCtcModelConfig(
              model: modelPath,
            ),
            tokens: tokensPath,
            numThreads: 2,
            debug: false,
            provider: 'cpu',
          ),
          decodingMethod: 'greedy_search',
        ),
      );
      _initialized = true;
    } catch (error) {
      _recognizer?.free();
      _recognizer = null;
      throw TasmiRecognizerException('Mesin tasmi’ gagal dimuat: $error');
    }
  }

  Future<String> recognizePcm(
    Float32List samples, {
    int sampleRate = 16000,
  }) async {
    await initialize();
    final recognizer = _recognizer;
    if (recognizer == null) {
      throw const TasmiRecognizerException('Recognizer belum siap.');
    }
    final stream = recognizer.createStream();
    try {
      stream.acceptWaveform(samples: samples, sampleRate: sampleRate);
      recognizer.decode(stream);
      return recognizer.getResult(stream).text;
    } finally {
      stream.free();
    }
  }

  /// Helper untuk WAV PCM yang sudah direkam/disimpan oleh recorder.
  Future<String> recognizeWav(File file) async {
    await initialize();
    final wave = sherpa.readWave(file.path);
    if (wave.sampleRate != 16000) {
      throw TasmiRecognizerException(
        'Sample rate WAV ${wave.sampleRate} Hz tidak didukung; perlu 16000 Hz.',
      );
    }
    return recognizePcm(wave.samples, sampleRate: wave.sampleRate);
  }

  void dispose() {
    _recognizer?.free();
    _recognizer = null;
    _initialized = false;
  }
}
