import 'dart:io';

import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../data/repositories/audio_repository.dart';

/// Pemutar murottal satu ayat. Dibuat malas agar test UI tidak menyentuh
/// plugin audio sampai pengguna benar-benar menekan putar.
class AudioController {
  AudioPlayer? _player;

  AudioPlayer get player => _player ??= AudioPlayer();

  Stream<PlayerState> get states => player.playerStateStream;

  Future<void> putar({
    required int ayahId,
    required String judul,
    required String album,
    required Qari qari,
    required Uri url,
    File? file,
  }) async {
    final source = file != null
        ? AudioSource.file(
            file.path,
            tag: MediaItem(id: '$ayahId', title: judul, album: album),
          )
        : AudioSource.uri(
            url,
            tag: MediaItem(id: '$ayahId', title: judul, album: album),
          );
    await player.setAudioSource(source);
    await player.play();
  }

  Future<void> berhenti() async {
    await _player?.stop();
  }

  Future<void> dispose() async {
    await _player?.dispose();
    _player = null;
  }
}
