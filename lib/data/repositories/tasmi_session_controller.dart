import 'dart:async';
import 'dart:typed_data';

import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import '../../domain/models/tasmi.dart';
import '../../domain/services/word_alignment_service.dart';
import 'muroqib_repository.dart';
import 'mushaf_repository.dart';
import 'tasmi_recognizer.dart';

sealed class TasmiState {
  const TasmiState();
}

class TasmiIdle extends TasmiState {
  const TasmiIdle();
}

class TasmiPreparing extends TasmiState {
  const TasmiPreparing();
}

class TasmiRecording extends TasmiState {
  const TasmiRecording({this.elapsed = Duration.zero});
  final Duration elapsed;
}

class TasmiProcessing extends TasmiState {
  const TasmiProcessing();
}

class TasmiFinished extends TasmiState {
  const TasmiFinished(this.result);
  final HasilTasmi result;
}

class TasmiFailure extends TasmiState {
  const TasmiFailure(this.message, {this.permanentlyDenied = false});
  final String message;
  final bool permanentlyDenied;
}

/// Mengorkestrasi permission mic, rekam segmen, offline ASR, alignment, dan
/// persistence. Karena quran-asr-tiny offline CTC, proses dilakukan per segmen
/// setelah tombol berhenti; UI tidak menjanjikan partial realtime.
class TasmiSessionController {
  TasmiSessionController({
    required this.recognizer,
    required this.repository,
    required this.mushaf,
    WordAlignmentService? alignment,
    AudioRecorder? recorder,
  }) : alignment = alignment ?? const WordAlignmentService(),
       recorder = recorder ?? AudioRecorder();

  final TasmiRecognizer recognizer;
  final MuroqibRepository repository;
  final MushafRepository mushaf;
  final WordAlignmentService alignment;
  final AudioRecorder recorder;
  StreamSubscription<Uint8List>? _audioSubscription;
  final _states = StreamController<TasmiState>.broadcast();
  TasmiState _state = const TasmiIdle();
  int? _sesiId;
  List<KataTarget> _target = const [];
  DateTime? _mulai;
  final _buffer = <int>[];

  TasmiState get state => _state;
  Stream<TasmiState> get states => _states.stream;

  void _emit(TasmiState state) {
    _state = state;
    if (!_states.isClosed) _states.add(state);
  }

  Future<void> mulai({
    required int ayatAwalId,
    required int ayatAkhirId,
    String modeTampilan = 'terbuka',
  }) async {
    if (_state is TasmiRecording || _state is TasmiPreparing) return;
    _emit(const TasmiPreparing());
    try {
      final permission = await Permission.microphone.request();
      if (!permission.isGranted) {
        _emit(
          TasmiFailure(
            permission.isPermanentlyDenied
                ? 'Izin mikrofon ditolak permanen. Buka Pengaturan Android untuk mengizinkan mikrofon.'
                : 'Izin mikrofon diperlukan untuk mulai menyimak bacaan.',
            permanentlyDenied: permission.isPermanentlyDenied,
          ),
        );
        return;
      }
      _target = await mushaf.targetTasmi(
        ayatAwalId: ayatAwalId,
        ayatAkhirId: ayatAkhirId,
      );
      if (_target.isEmpty) {
        _emit(const TasmiFailure('Rentang ayat tidak memiliki kata target.'));
        return;
      }
      await recognizer.initialize();
      _sesiId = await repository.mulaiSesi(
        jenis: 'tasmi',
        ayatAwalId: ayatAwalId,
        ayatAkhirId: ayatAkhirId,
        modeTampilan: modeTampilan,
      );
      _buffer.clear();
      _mulai = DateTime.now();
      final stream = await recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
          streamBufferSize: 3200,
        ),
      );
      _audioSubscription = stream.listen(
        _buffer.addAll,
        onError: (Object error) {
          _emit(TasmiFailure('Rekaman gagal: $error'));
        },
      );
      _emit(const TasmiRecording());
    } catch (error) {
      _emit(TasmiFailure('Tidak dapat memulai tasmi’: $error'));
    }
  }

  Future<void> berhenti() async {
    if (_state is! TasmiRecording) return;
    _emit(const TasmiProcessing());
    try {
      await _audioSubscription?.cancel();
      _audioSubscription = null;
      await recorder.stop();
      final pcm = _pcm16ToFloat32(_buffer);
      final teks = await recognizer.recognizePcm(pcm);
      final result = alignment.selaraskan(
        target: _target,
        teksDikenali: teks,
        durasi: DateTime.now().difference(_mulai ?? DateTime.now()),
      );
      final sesiId = _sesiId;
      if (sesiId != null) {
        await repository.selesaikanSesi(sesiId: sesiId, hasil: result);
      }
      _emit(TasmiFinished(result));
    } catch (error) {
      _emit(TasmiFailure('Sesi tidak dapat diproses: $error'));
    }
  }

  Future<void> batalkan() async {
    await _audioSubscription?.cancel();
    _audioSubscription = null;
    await recorder.cancel();
    _buffer.clear();
    _emit(const TasmiIdle());
  }

  Future<void> dispose() async {
    await _audioSubscription?.cancel();
    await recorder.dispose();
    recognizer.dispose();
    await _states.close();
  }

  static Float32List _pcm16ToFloat32(List<int> bytes) {
    final count = bytes.length ~/ 2;
    final output = Float32List(count);
    for (var i = 0; i < count; i++) {
      final value = bytes[i * 2] | (bytes[i * 2 + 1] << 8);
      final signed = value >= 0x8000 ? value - 0x10000 : value;
      output[i] = signed / 32768.0;
    }
    return output;
  }
}
