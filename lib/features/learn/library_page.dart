import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/section_badge.dart';
import '../../l10n/app_localizations.dart';
import '../soundscapes/mini_player.dart';
import '../soundscapes/soundscape_list.dart';
import 'article_reader_page.dart';
import 'learn_article.dart';
import 'learn_catalog.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  int _section = 0; // 0 = Articoli, 1 = Suoni
  LearnCategory? _category; // null = Tutti

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final articles = learnArticles(
        category: _category,
        lang: Localizations.localeOf(context).languageCode);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.libArticles),
                selected: _section == 0,
                onSelected: (_) => setState(() => _section = 0),
              ),
              ChoiceChip(
                label: Text(l10n.libSounds),
                selected: _section == 1,
                onSelected: (_) => setState(() => _section = 1),
              ),
            ],
          ),
        ),
        if (_section == 0) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l10n.libAll),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                for (final c in LearnCategory.values)
                  ChoiceChip(
                    label: Text(learnCategoryLabel(l10n, c)),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              children: [
                for (final a in articles)
                  _ArticleCard(
                    article: a,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ArticleReaderPage(article: a)),
                    ),
                  ),
              ],
            ),
          ),
        ] else
          const Expanded(child: SoundscapeList()),
        const MiniPlayer(),
      ],
    );
  }
}

/// Card di un articolo: badge categoria·durata, titolo, estratto, "Leggi articolo →".
class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article, required this.onTap});
  final LearnArticle article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionBadge(
                  l10n.contentMeta(
                      learnCategoryLabel(l10n, article.category), article.minutes),
                  AppColors.terracotta,
                ),
                const SizedBox(height: 12),
                Text(
                  article.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  article.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyMedium?.copyWith(color: muted, height: 1.35),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      l10n.libReadArticle.toUpperCase(),
                      style: t.labelLarge?.copyWith(
                        color: AppColors.terracotta,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward,
                        size: 18, color: AppColors.terracotta),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
