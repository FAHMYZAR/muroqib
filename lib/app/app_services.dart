import 'audio_controller.dart';
import '../data/repositories/audio_repository.dart';
import '../data/repositories/model_download_repository.dart';
import '../data/repositories/muroqib_repository.dart';
import '../data/repositories/mushaf_repository.dart';
import '../data/repositories/tasmi_recognizer.dart';

/// Layanan aplikasi yang dibuat sekali saat startup dan dibagikan ke layar.
class AppServices {
  const AppServices({
    required this.mushaf,
    required this.user,
    required this.models,
    required this.recognizer,
    this.audio,
    this.audioRepository,
  });

  final MushafRepository mushaf;
  final MuroqibRepository user;
  final ModelDownloadRepository models;
  final TasmiRecognizer recognizer;
  final AudioController? audio;
  final AudioRepository? audioRepository;
}
