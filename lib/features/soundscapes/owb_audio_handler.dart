import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

import 'soundscape_track.dart';

/// AudioHandler che ospita un [AudioPlayer] just_audio dentro `audio_service`,
/// esponendo MediaItem + stato al sistema (notifica media + lock-screen).
/// DEVICE-ONLY (Task 2 Piano 18). Verificato su emulatore x86_64.
class OwbAudioHandler extends BaseAudioHandler {
  OwbAudioHandler() {
    _player.playbackEventStream.listen(_broadcastState);
  }

  final AudioPlayer _player = AudioPlayer();

  /// Carica e avvia un soundscape, pubblicando il MediaItem per il sistema.
  Future<void> playTrack(SoundscapeTrack track) async {
    mediaItem.add(MediaItem(
      id: track.asset,
      title: track.title,
      album: 'Soundscapes',
    ));
    await _player.setAsset(track.asset);
    await _player.setLoopMode(LoopMode.one);
    unawaited(_player.play()); // loop: il Future di play() non termina
  }

  @override
  Future<void> play() async => unawaited(_player.play());

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }

  void _broadcastState(PlaybackEvent event) {
    final playing = _player.playing;
    playbackState.add(playbackState.value.copyWith(
      controls: [
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
      ],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: playing,
      updatePosition: _player.position,
    ));
  }
}
