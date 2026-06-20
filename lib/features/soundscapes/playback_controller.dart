import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'audio_backend.dart';
import 'soundscape_track.dart';

class PlaybackState {
  const PlaybackState({this.track, this.isPlaying = false});
  final SoundscapeTrack? track;
  final bool isPlaying;

  PlaybackState copyWith({SoundscapeTrack? track, bool? isPlaying}) =>
      PlaybackState(track: track ?? this.track, isPlaying: isPlaying ?? this.isPlaying);
}

final audioBackendProvider = Provider<AudioBackend>((ref) => const SilentAudioBackend());

final playbackControllerProvider =
    NotifierProvider<PlaybackController, PlaybackState>(PlaybackController.new);

class PlaybackController extends Notifier<PlaybackState> {
  @override
  PlaybackState build() => const PlaybackState();

  AudioBackend get _backend => ref.read(audioBackendProvider);

  Future<void> play(SoundscapeTrack track) async {
    await _backend.play(track.asset);
    state = PlaybackState(track: track, isPlaying: true);
  }

  Future<void> pause() async {
    await _backend.pause();
    state = state.copyWith(isPlaying: false);
  }

  Future<void> resume() async {
    final track = state.track;
    if (track == null) return;
    await _backend.play(track.asset);
    state = state.copyWith(isPlaying: true);
  }

  Future<void> stop() async {
    await _backend.stop();
    state = const PlaybackState();
  }
}
