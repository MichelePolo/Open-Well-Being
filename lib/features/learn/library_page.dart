import 'package:flutter/material.dart';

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
              children: [
                for (final a in articles)
                  Card(
                    child: ListTile(
                      title: Text(a.title),
                      subtitle: Text(l10n.contentMeta(learnCategoryLabel(l10n, a.category), a.minutes)),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ArticleReaderPage(article: a)),
                      ),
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
