import 'package:flutter/material.dart';

import 'learn_article.dart';

class ArticleReaderPage extends StatelessWidget {
  const ArticleReaderPage({super.key, required this.article});
  final LearnArticle article;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(article.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${learnCategoryLabels[article.category]} · ${article.minutes} min',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 16),
          Text(article.body, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          Text(
            'Contenuto educativo, non sostituisce un consiglio medico.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
