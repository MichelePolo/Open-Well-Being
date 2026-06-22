import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/soundscapes/audio_backend.dart';
import 'package:open_well_being/features/soundscapes/playback_controller.dart';
import 'package:open_well_being/features/soundscapes/soundscape_catalog.dart';
import 'package:open_well_being/features/soundscapes/soundscape_track.dart';

class _RecordingBackend implements AudioBackend {
  final List<String> events = [];
  @override
  Future<void> play(SoundscapeTrack track) async => events.add('play:${track.asset}');
  @override
  Future<void> pause() async => events.add('pause');
  @override
  Future<void> stop() async => events.add('stop');
}

void main() {
  test('play imposta track + isPlaying e chiama il backend', () async {
    final backend = _RecordingBackend();
    final container = ProviderContainer(
      overrides: [audioBackendProvider.overrideWithValue(backend)],
    );
    addTearDown(container.dispose);

    final track = soundscapeCatalog.first;
    await container.read(playbackControllerProvider.notifier).play(track);

    final state = container.read(playbackControllerProvider);
    expect(state.track?.id, track.id);
    expect(state.isPlaying, true);
    expect(backend.events, contains('play:${track.asset}'));
  });

  test('pause e stop aggiornano lo stato', () async {
    final backend = _RecordingBackend();
    final container = ProviderContainer(
      overrides: [audioBackendProvider.overrideWithValue(backend)],
    );
    addTearDown(container.dispose);
    final ctrl = container.read(playbackControllerProvider.notifier);

    await ctrl.play(soundscapeCatalog.first);
    await ctrl.pause();
    expect(container.read(playbackControllerProvider).isPlaying, false);
    expect(container.read(playbackControllerProvider).track, isNotNull);

    await ctrl.stop();
    expect(container.read(playbackControllerProvider).track, isNull);
    expect(backend.events, containsAllInOrder(['pause', 'stop']));
  });
}
