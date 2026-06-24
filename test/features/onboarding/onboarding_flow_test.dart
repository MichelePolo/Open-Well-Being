import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/l10n/app_localizations.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/profile_repository.dart';
import 'package:open_well_being/domain/models/user_profile.dart';
import 'package:open_well_being/features/onboarding/onboarding_flow.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late ProfileRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_onb');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('user_profile');
    repo = ProfileRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  Future<void> pumpFlow(WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [profileRepositoryProvider.overrideWithValue(repo)],
      child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('it'),
          home: OnboardingFlow()),
    ));
  }

  testWidgets('completa onboarding saltando il wizard e PERSISTE il profilo',
      (tester) async {
    await tester.runAsync(() async {
      await pumpFlow(tester);
      await tester.tap(find.text('Inizia'));
      await tester.pump();
      await tester.tap(find.text('Accetto')); // consenso (subito dopo benvenuto)
      await tester.pump();
      // step wizard: salta
      await tester.tap(find.text('Salta'));
      await tester.pump();
      await tester.tap(find.text('Ansia'));
      await tester.tap(find.text('Continua')); // obiettivi → completa
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });

    final reread = await ProfileRepository(box).loadOrCreateGuest();
    expect(reread.onboardingCompleted, true);
    expect(reread.selectedGoals, isNotEmpty);
    // saltato → nessun dato personale
    expect(reread.firstName, isNull);
    expect(reread.pronoun, Pronoun.nonSpecificato);
  });

  testWidgets('il wizard salva nome e pronome nel profilo', (tester) async {
    await tester.runAsync(() async {
      await pumpFlow(tester);
      await tester.tap(find.text('Inizia'));
      await tester.pump();
      await tester.tap(find.text('Accetto')); // consenso (subito dopo benvenuto)
      await tester.pump();
      // compila nome + pronome
      await tester.enterText(find.byType(TextField).first, 'Marco');
      await tester.pump();
      await tester.tap(find.text('lui (maschile)'));
      await tester.pump();
      await tester.tap(find.text('Continua')); // esce dal wizard
      await tester.pump();
      await tester.tap(find.text('Continua')); // obiettivi → completa
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });

    final reread = await ProfileRepository(box).loadOrCreateGuest();
    expect(reread.firstName, 'Marco');
    expect(reread.pronoun, Pronoun.lui);
    expect(reread.onboardingCompleted, true);
  });
}
