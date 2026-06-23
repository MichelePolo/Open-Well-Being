import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/l10n/app_localizations.dart';
import 'package:open_well_being/features/settings/info_page.dart';

void main() {
  testWidgets('mostra missione e disclaimer', (tester) async {
    await tester.pumpWidget(const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: InfoPage()));
    expect(find.text('Info sul Progetto'), findsWidgets);
    expect(find.textContaining('gratuita'), findsWidgets);
    expect(find.textContaining('non è un servizio medico'), findsOneWidget);
  });
}
