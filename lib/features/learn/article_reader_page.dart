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
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            // Header: badge categoria·durata + chiusura.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SectionBadge(
                    '${learnCategoryLabel(l10n, article.category)} · '
                    '${l10n.readMinutes(article.minutes)}',
                    AppColors.terracotta,
                  ),
                ),
                const SizedBox(width: 12),
                _CloseButton(onTap: () => Navigator.of(context).maybePop()),
              ],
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
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        color: Color(0xFFF3EFEA),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: const Icon(Icons.close),
        color: AppColors.textDark,
        tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        onPressed: onTap,
      ),
    );
  }
}
