import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/l10n/app_localizations.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/profile_repository.dart';
import 'package:open_well_being/domain/vocab/goal.dart';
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

  Future<void> tapVisible(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await tester.pump();
  }

  testWidgets('flusso completo: nome → obiettivo → procedi in locale, persiste',
      (tester) async {
    await tester.runAsync(() async {
      await pumpFlow(tester);
      // Fase 1
      expect(find.text('Iniziamo l\'esplorazione'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Michele');
      await tapVisible(tester, find.text('Iniziamo l\'esplorazione'));
      // Fase 2
      expect(find.text('Quali sono i tuoi obiettivi di benessere?'), findsOneWidget);
      await tapVisible(tester, find.text('Ridurre l\'Ansia'));
      await tapVisible(tester, find.text('Continua'));
      // Fase 3
      expect(find.text('Sincronizzazione Account (Opzionale)'), findsOneWidget);
      await tapVisible(tester, find.text('Procedi in locale'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });

    final reread = await ProfileRepository(box).loadOrCreateGuest();
    expect(reread.onboardingCompleted, true);
    expect(reread.firstName, 'Michele');
    expect(reread.selectedGoals, contains(Goal.reduceAnxiety));
  });

  testWidgets('Google/Apple mostrano "presto disponibile"', (tester) async {
    await pumpFlow(tester);
    await tapVisible(tester, find.text('Iniziamo l\'esplorazione')); // → Fase 2
    await tapVisible(tester, find.text('Continua')); // → Fase 3 (anche senza obiettivi)
    await tapVisible(tester, find.text('Sincronizza con Google'));
    await tester.pump();
    expect(find.text('Sincronizzazione non ancora disponibile'), findsOneWidget);
  });

  testWidgets('Indietro torna alla fase precedente', (tester) async {
    await pumpFlow(tester);
    await tapVisible(tester, find.text('Iniziamo l\'esplorazione')); // → Fase 2
    expect(find.text('Quali sono i tuoi obiettivi di benessere?'), findsOneWidget);
    await tapVisible(tester, find.text('Indietro')); // → Fase 1
    expect(find.text('Iniziamo l\'esplorazione'), findsOneWidget);
  });
}
