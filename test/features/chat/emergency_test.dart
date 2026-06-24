import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/chat/emergency.dart';
import 'package:open_well_being/l10n/app_localizations.dart';
import 'package:open_well_being/l10n/app_localizations_it.dart';

void main() {
  final res = emergencyResourcesFor(AppLocalizationsIt());

  test('esistono risorse di default con numeri non vuoti', () {
    expect(res, isNotEmpty);
    for (final r in res) {
      expect(r.phone.trim(), isNotEmpty);
      expect(r.name.trim(), isNotEmpty);
    }
  });

  test('include una risorsa dedicata ai minori (Telefono Azzurro)', () {
    expect(res.any((r) => r.name.toLowerCase().contains('azzurro')), true);
  });

  testWidgets('mostra disclaimer, risorse e invoca onCall', (tester) async {
    String? called;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      home: Scaffold(
        body: EmergencySupport(
          resources: const [
            EmergencyResource(name: 'Test Line', phone: '112', description: 'desc'),
          ],
          onCall: (p) => called = p,
        ),
      ),
    ));
    expect(find.textContaining('servizio di emergenza'), findsWidgets);
    expect(find.text('Test Line'), findsOneWidget);
    expect(find.textContaining('112'), findsOneWidget);
    await tester.tap(find.text('Chiama').first);
    await tester.pump();
    expect(called, '112');
  });
}
