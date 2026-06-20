import 'soundscape_track.dart';

/// Catalogo dei soundscapes. Gli `asset` sono path placeholder: i file audio
/// CC0 e il backend reale (just_audio/audio_service) sono un follow-up.
const List<SoundscapeTrack> soundscapeCatalog = [
  SoundscapeTrack(
    id: 'pioggia',
    title: 'Pioggia d\'autunno',
    category: SoundscapeCategory.sleep,
    minutes: 30,
    asset: 'assets/audio/pioggia.ogg',
  ),
  SoundscapeTrack(
    id: 'onde-focus',
    title: 'Onde per il focus',
    category: SoundscapeCategory.focus,
    minutes: 20,
    asset: 'assets/audio/onde-focus.ogg',
  ),
  SoundscapeTrack(
    id: 'respiro-guidato',
    title: 'Respiro guidato',
    category: SoundscapeCategory.meditation,
    minutes: 10,
    asset: 'assets/audio/respiro-guidato.ogg',
  ),
];

List<SoundscapeTrack> soundscapes({SoundscapeCategory? category}) {
  if (category == null) return soundscapeCatalog;
  return soundscapeCatalog.where((t) => t.category == category).toList();
}
