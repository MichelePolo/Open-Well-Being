import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/settings/why_eliza_page.dart';
import 'package:open_well_being/l10n/app_localizations.dart';

void main() {
  Widget harness() => const MaterialApp(
        locale: Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: WhyElizaPage(),
      );

  testWidgets('mostra i tre racconti e i link a Wikipedia', (tester) async {
    // viewport alto: tutte e tre le sezioni del ListView restano onstage
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(harness());
    await tester.pump();
    // intro + tre sezioni (chatbot, Shaw, Ovidio)
    expect(find.textContaining('radici profonde'), findsOneWidget);
    expect(find.text('ELIZA, il primo chatbot'), findsOneWidget);
    expect(find.text('Eliza Doolittle e il «Pigmalione» di Shaw'), findsOneWidget);
    expect(find.text('Pigmalione e Galatea (Ovidio)'), findsOneWidget);
    // tre link "Apri su Wikipedia"
    expect(find.text('Apri su Wikipedia'), findsNWidgets(3));
  });
}
