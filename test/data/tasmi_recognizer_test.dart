import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

/// Uji nyata bahwa model quran-asr-tiny dapat dimuat oleh sherpa-onnx dan
/// menerima input PCM 16 kHz. Tidak menguji akurasi karena tidak ada rekaman
/// suara pada repository.
void main() {
  final model = File('models/quran-asr-tiny/model.int8.onnx');
  final tokens = File('models/quran-asr-tiny/tokens.txt');

  test(
    'model tasmi dapat dimuat dan decode audio hening',
    () async {
      await sherpa.initBindingsAsync();
      final recognizer = await sherpa.OfflineRecognizer.createAsync(
        sherpa.OfflineRecognizerConfig(
          feat: const sherpa.FeatureConfig(sampleRate: 16000, featureDim: 80),
          model: sherpa.OfflineModelConfig(
            zipformerCtc: sherpa.OfflineZipformerCtcModelConfig(
              model: model.path,
            ),
            tokens: tokens.path,
            numThreads: 1,
            debug: false,
          ),
          decodingMethod: 'greedy_search',
        ),
      );
      final stream = recognizer.createStream();
      stream.acceptWaveform(samples: Float32List(16000), sampleRate: 16000);
      recognizer.decode(stream);
      final result = recognizer.getResult(stream);
      expect(result.text, isA<String>());
      stream.free();
      recognizer.free();
    },
    // Integrasi native dijalankan terpisah dengan LD_LIBRARY_PATH karena
    // flutter test biasa tidak menambahkan .so sherpa-onnx ke loader Linux.
    skip: 'Jalankan terpisah dengan LD_LIBRARY_PATH untuk smoke test native.',
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
