import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/app/app_root.dart';
import 'package:open_well_being/app/providers.dart';

void main() {
  testWidgets('profilo nuovo (onboarding non fatto) -> mostra Onboarding', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        appStartProvider.overrideWith((_) async => false),
      ],
      child: const MaterialApp(home: AppRoot()),
    ));
    // prima pump: stato loading; seconda pump: FutureProvider risolto
    await tester.pump();
    await tester.pump();
    expect(find.text('Inizia'), findsOneWidget); // schermata di benvenuto
  });

  testWidgets('onboarding completato -> mostra AppShell', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        appStartProvider.overrideWith((_) async => true),
      ],
      child: const MaterialApp(home: AppRoot()),
    ));
    // prima pump: stato loading; seconda pump: FutureProvider risolto
    await tester.pump();
    await tester.pump();
    expect(find.text('Libreria'), findsWidgets); // bottom nav dell'AppShell
  });
}
