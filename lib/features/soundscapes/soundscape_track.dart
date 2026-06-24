import '../../l10n/app_localizations.dart';

enum SoundscapeCategory { sleep, focus, meditation }

/// Etichetta localizzata di una categoria di soundscape.
String soundscapeCategoryLabel(AppLocalizations l10n, SoundscapeCategory c) =>
    switch (c) {
      SoundscapeCategory.sleep => l10n.soundCatSleep,
      SoundscapeCategory.focus => l10n.soundCatFocus,
      SoundscapeCategory.meditation => l10n.soundCatMeditation,
    };

class SoundscapeTrack {
  const SoundscapeTrack({
    required this.id,
    required this.title,
    required this.category,
    required this.minutes,
    required this.asset,
  });

  final String id;
  final String title;
  final SoundscapeCategory category;
  final int minutes;
  final String asset;
}
