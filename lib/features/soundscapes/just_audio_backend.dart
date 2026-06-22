import 'dart:async';

import 'package:just_audio/just_audio.dart';

import 'audio_backend.dart';
import 'soundscape_track.dart';

/// Implementazione reale di [AudioBackend] con `just_audio`. Riproduzione in
/// loop dei soundscapes dal bundle. Verificata su emulatore x86_64.
///
/// NB: `AudioPlayer.play()` ritorna un Future che si completa a fine traccia
/// (mai, in LoopMode.one) → NON va atteso, altrimenti il chiamante resta appeso.
class JustAudioBackend implements AudioBackend {
  JustAudioBackend([AudioPlayer? player]) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  String? _current;

  @override
  Future<void> play(SoundscapeTrack track) async {
    final source = track.asset;
    if (_current != source) {
      await _player.setAsset(source);
      await _player.setLoopMode(LoopMode.one);
      _current = source;
    }
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() async {
    await _player.stop();
    _current = null; // ricarica l'asset al prossimo play
  }
}
