abstract class AudioBackend {
  Future<void> play(String source);
  Future<void> pause();
  Future<void> stop();
}

/// Backend di default: non emette suono. Il backend reale (just_audio /
/// audio_service, con file CC0 e controlli da lock-screen) è un follow-up.
class SilentAudioBackend implements AudioBackend {
  const SilentAudioBackend();
  @override
  Future<void> play(String source) async {}
  @override
  Future<void> pause() async {}
  @override
  Future<void> stop() async {}
}
