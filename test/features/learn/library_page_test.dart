import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/l10n/app_localizations.dart';
import 'package:open_well_being/features/learn/article_reader_page.dart';
import 'package:open_well_being/features/learn/library_page.dart';

void main() {
  testWidgets('mostra i filtri e degli articoli; il tap apre il lettore', (tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: Scaffold(body: LibraryPage())),
    ));
    await tester.pump();
    expect(find.text('Tutti'), findsOneWidget);
    expect(find.text('Tre respiri per spezzare l\'ansia'), findsOneWidget);

    await tester.tap(find.text('Tre respiri per spezzare l\'ansia'));
    await tester.pumpAndSettle();
    expect(find.byType(ArticleReaderPage), findsOneWidget);
  });

  testWidgets('filtrando per Sonno restano solo gli articoli di Sonno', (tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: Scaffold(body: LibraryPage())),
    ));
    await tester.pump();
    await tester.tap(find.text('Sonno'));
    await tester.pump();
    expect(find.text('Un rituale serale per dormire meglio'), findsOneWidget);
    expect(find.text('Tre respiri per spezzare l\'ansia'), findsNothing);
  });

  testWidgets('passando a Suoni mostra i soundscapes', (tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: Scaffold(body: LibraryPage())),
    ));
    await tester.pump();
    await tester.tap(find.text('Suoni'));
    await tester.pump();
    expect(find.text('Pioggia d\'autunno'), findsOneWidget);
  });
}
