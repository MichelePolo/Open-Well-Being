import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/soundscapes/soundscape_track.dart';
import 'package:open_well_being/features/soundscapes/soundscape_catalog.dart';

void main() {
  test('catalogo non vuoto, tutte le categorie, id univoci, durata positiva', () {
    expect(soundscapeCatalog, isNotEmpty);
    for (final c in SoundscapeCategory.values) {
      expect(soundscapes(category: c), isNotEmpty, reason: 'manca $c');
    }
    final ids = soundscapeCatalog.map((t) => t.id).toSet();
    expect(ids.length, soundscapeCatalog.length);
    expect(soundscapeCatalog.every((t) => t.minutes > 0 && t.asset.isNotEmpty), true);
  });

  test('soundscapes filtra per categoria', () {
    final focus = soundscapes(category: SoundscapeCategory.focus);
    expect(focus.every((t) => t.category == SoundscapeCategory.focus), true);
    expect(soundscapes().length, soundscapeCatalog.length);
  });
}
