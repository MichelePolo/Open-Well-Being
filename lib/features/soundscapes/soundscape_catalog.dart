import 'soundscape_track.dart';

/// Catalogo dei soundscapes. I file audio (`.wav` in `assets/audio/`) sono
/// placeholder generati (pubblico dominio), sostituibili con brani CC0 curati.
const List<SoundscapeTrack> soundscapeCatalog = [
  SoundscapeTrack(
    id: 'pioggia',
    title: 'Pioggia d\'autunno',
    category: SoundscapeCategory.sleep,
    minutes: 30,
    asset: 'assets/audio/pioggia.wav',
  ),
  SoundscapeTrack(
    id: 'onde-focus',
    title: 'Onde per il focus',
    category: SoundscapeCategory.focus,
    minutes: 20,
    asset: 'assets/audio/onde-focus.wav',
  ),
  SoundscapeTrack(
    id: 'respiro-guidato',
    title: 'Respiro guidato',
    category: SoundscapeCategory.meditation,
    minutes: 10,
    asset: 'assets/audio/respiro-guidato.wav',
  ),
];

List<SoundscapeTrack> soundscapes({SoundscapeCategory? category}) {
  if (category == null) return soundscapeCatalog;
  return soundscapeCatalog.where((t) => t.category == category).toList();
}
