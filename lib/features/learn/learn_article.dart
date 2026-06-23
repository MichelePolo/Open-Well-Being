import '../../l10n/app_localizations.dart';

enum LearnCategory { anxiety, productivity, sleep, mindfulness }

/// Etichetta localizzata di una categoria della Libreria.
String learnCategoryLabel(AppLocalizations l10n, LearnCategory c) => switch (c) {
      LearnCategory.anxiety => l10n.learnCatAnxiety,
      LearnCategory.productivity => l10n.learnCatProductivity,
      LearnCategory.sleep => l10n.learnCatSleep,
      LearnCategory.mindfulness => l10n.learnCatMindfulness,
    };

class LearnArticle {
  const LearnArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.minutes,
    required this.body,
  });

  final String id;
  final String title;
  final LearnCategory category;
  final int minutes;
  final String body;
}
