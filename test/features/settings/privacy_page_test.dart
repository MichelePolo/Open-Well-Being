import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/settings/privacy_page.dart';
import 'package:open_well_being/l10n/app_localizations.dart';

void main() {
  testWidgets('mostra l\'informativa con le sezioni chiave', (tester) async {
    // viewport alto: la ListView costruisce tutte le sezioni (anche sotto la piega)
    tester.view.physicalSize = const Size(1000, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale('it'),
      home: PrivacyPage(),
    ));

    expect(find.text('Informativa sulla privacy'), findsOneWidget);
    expect(find.textContaining('local-first'), findsWidgets);
    // disclosure rete verso terzi
    expect(find.textContaining('Hugging Face'), findsOneWidget);
    // niente vendita dati
    expect(find.textContaining('non vendiamo'), findsOneWidget);
    // controlli utente
    expect(find.textContaining('Cancella tutti i dati'), findsOneWidget);
  });
}
