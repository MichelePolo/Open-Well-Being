import 'package:flutter/material.dart';

import 'article_reader_page.dart';
import 'learn_article.dart';
import 'learn_catalog.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  LearnCategory? _category; // null = Tutti

  @override
  Widget build(BuildContext context) {
    final articles = learnArticles(category: _category);
    return Scaffold(
      appBar: AppBar(title: const Text('Libreria')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Tutti'),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                for (final c in LearnCategory.values)
                  ChoiceChip(
                    label: Text(learnCategoryLabels[c]!),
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
                      subtitle: Text('${learnCategoryLabels[a.category]} · ${a.minutes} min'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ArticleReaderPage(article: a)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
