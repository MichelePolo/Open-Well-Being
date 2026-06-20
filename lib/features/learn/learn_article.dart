enum LearnCategory { anxiety, productivity, sleep, mindfulness }

const Map<LearnCategory, String> learnCategoryLabels = {
  LearnCategory.anxiety: 'Ansia',
  LearnCategory.productivity: 'Produttività',
  LearnCategory.sleep: 'Sonno',
  LearnCategory.mindfulness: 'Consapevolezza',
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
