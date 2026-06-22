import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/l10n/app_localizations.dart';

Widget _probe(Locale locale) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (ctx) => Text(AppLocalizations.of(ctx)!.navLibrary),
      ),
    );

void main() {
  testWidgets('label localizzata IT vs EN', (tester) async {
    await tester.pumpWidget(_probe(const Locale('it')));
    expect(find.text('Libreria'), findsOneWidget);

    await tester.pumpWidget(_probe(const Locale('en')));
    await tester.pump();
    expect(find.text('Library'), findsOneWidget);
  });
}
