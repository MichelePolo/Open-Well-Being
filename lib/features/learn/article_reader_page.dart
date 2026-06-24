import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'learn_article.dart';

class ArticleReaderPage extends StatelessWidget {
  const ArticleReaderPage({super.key, required this.article});
  final LearnArticle article;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(article.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.contentMeta(learnCategoryLabel(l10n, article.category), article.minutes),
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 16),
          Text(article.body, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          Text(
            l10n.readerDisclaimer,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
