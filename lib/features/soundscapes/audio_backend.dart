import 'soundscape_track.dart';

abstract class AudioBackend {
  Future<void> play(SoundscapeTrack track);
  Future<void> pause();
  Future<void> stop();
}

/// Backend di default: non emette suono. Il backend reale (just_audio /
/// audio_service, con file CC0 e controlli da lock-screen) è un follow-up.
class SilentAudioBackend implements AudioBackend {
  const SilentAudioBackend();
  @override
  Future<void> play(SoundscapeTrack track) async {}
  @override
  Future<void> pause() async {}
  @override
  Future<void> stop() async {}
}
