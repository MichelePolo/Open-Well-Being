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

/// Catalogo soundscapes in inglese (stessi id/categorie/minuti/asset).
const List<SoundscapeTrack> soundscapeCatalogEn = [
  SoundscapeTrack(
    id: 'pioggia',
    title: 'Autumn rain',
    category: SoundscapeCategory.sleep,
    minutes: 30,
    asset: 'assets/audio/pioggia.wav',
  ),
  SoundscapeTrack(
    id: 'onde-focus',
    title: 'Waves for focus',
    category: SoundscapeCategory.focus,
    minutes: 20,
    asset: 'assets/audio/onde-focus.wav',
  ),
  SoundscapeTrack(
    id: 'respiro-guidato',
    title: 'Guided breath',
    category: SoundscapeCategory.meditation,
    minutes: 10,
    asset: 'assets/audio/respiro-guidato.wav',
  ),
];

List<SoundscapeTrack> soundscapes({SoundscapeCategory? category, String lang = 'it'}) {
  final catalog = lang == 'en' ? soundscapeCatalogEn : soundscapeCatalog;
  if (category == null) return catalog;
  return catalog.where((t) => t.category == category).toList();
}
