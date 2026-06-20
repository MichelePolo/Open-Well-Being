enum SoundscapeCategory { sleep, focus, meditation }

const Map<SoundscapeCategory, String> soundscapeCategoryLabels = {
  SoundscapeCategory.sleep: 'Sonno',
  SoundscapeCategory.focus: 'Focus',
  SoundscapeCategory.meditation: 'Meditazione',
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
