import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/section_badge.dart';
import '../../l10n/app_localizations.dart';
import 'learn_article.dart';

class ArticleReaderPage extends StatelessWidget {
  const ArticleReaderPage({super.key, required this.article});
  final LearnArticle article;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Scaffold(
      // Freccia indietro a sinistra (come la schermata Dettagli), niente titolo.
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          // Badge a larghezza del contenuto (come in Home).
          Align(
            alignment: Alignment.centerLeft,
            child: SectionBadge(
              l10n.contentMeta(
                  learnCategoryLabel(l10n, article.category), article.minutes),
              AppColors.terracotta,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            article.title,
            style: t.headlineMedium
                ?.copyWith(fontStyle: FontStyle.italic, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          Text(
            article.body,
            style: t.bodyLarge?.copyWith(height: 1.55, color: AppColors.textDark),
          ),
          const SizedBox(height: 28),
          const Divider(),
          const SizedBox(height: 8),
          Text(l10n.readerDisclaimer, style: t.bodySmall?.copyWith(color: muted)),
        ],
      ),
    );
  }
}
