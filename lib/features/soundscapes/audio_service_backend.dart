import 'audio_backend.dart';
import 'owb_audio_handler.dart';
import 'soundscape_track.dart';

/// [AudioBackend] reale che delega all'[OwbAudioHandler] di audio_service
/// (riproduzione in background + controlli da notifica/lock-screen).
class AudioServiceBackend implements AudioBackend {
  AudioServiceBackend(this._handler);

  final OwbAudioHandler _handler;

  @override
  Future<void> play(SoundscapeTrack track) => _handler.playTrack(track);

  @override
  Future<void> pause() => _handler.pause();

  @override
  Future<void> stop() => _handler.stop();
}
