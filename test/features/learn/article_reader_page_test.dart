import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/l10n/app_localizations.dart';
import 'package:open_well_being/features/learn/article_reader_page.dart';
import 'package:open_well_being/features/learn/learn_article.dart';

void main() {
  testWidgets('mostra titolo, corpo, durata e disclaimer', (tester) async {
    const article = LearnArticle(
      id: 'x',
      title: 'Titolo Test',
      category: LearnCategory.anxiety,
      minutes: 3,
      body: 'Corpo dell\'articolo di prova.',
    );
    await tester.pumpWidget(const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: ArticleReaderPage(article: article)));
    expect(find.text('Titolo Test'), findsWidgets);
    expect(find.text('Corpo dell\'articolo di prova.'), findsOneWidget);
    expect(find.textContaining('3 MIN'), findsOneWidget);
    expect(find.textContaining('non sostituisce un consiglio medico'), findsOneWidget);
  });
}
