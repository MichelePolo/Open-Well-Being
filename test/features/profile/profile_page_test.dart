import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/data/profile_repository.dart';
import 'package:open_well_being/domain/models/user_profile.dart';
import 'package:open_well_being/domain/vocab/goal.dart';
import 'package:open_well_being/features/profile/profile_page.dart';
import 'package:open_well_being/l10n/app_localizations.dart';

void main() {
  late Directory tmp;
  late Box<String> profileBox;
  late Box<String> moodBox;
  late Box<String> habitBox;
  late ProfileRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_profile');
    Hive.init(tmp.path);
    profileBox = await Hive.openBox<String>('user_profile');
    moodBox = await Hive.openBox<String>('mood_logs');
    habitBox = await Hive.openBox<String>('habit_tracker');
    repo = ProfileRepository(profileBox);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  Widget harness() => ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(repo),
          moodRepositoryProvider.overrideWithValue(MoodRepository(moodBox)),
          habitRepositoryProvider.overrideWithValue(HabitRepository(habitBox)),
        ],
        child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('it'),
            home: ProfilePage()),
      );

  testWidgets('precompila i dati e salva le modifiche', (tester) async {
    await tester.runAsync(() async {
      await repo.save(UserProfile.guest().copyWith(firstName: 'Anna'));
      await tester.pumpWidget(harness());
      await tester.pump();
      await tester.pump();

      expect(find.text('Anna'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Anna Maria');
      await tester.pump();
      await tester.tap(find.text('Salva'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });

    final reread = await ProfileRepository(profileBox).loadOrCreateGuest();
    expect(reread.firstName, 'Anna Maria');
  });

  testWidgets('accordion espanso mostra aree attive e azione reset', (tester) async {
    // Viewport alto: tutto il contenuto è visibile senza scroll (evita
    // ensureVisible/animazioni che, dentro runAsync, manderebbero in stallo).
    tester.view.physicalSize = const Size(1200, 3400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      await repo.save(UserProfile.guest().copyWith(
        onboardingCompleted: true,
        firstName: 'Anna',
        selectedGoals: [Goal.stress],
      ));
      await tester.pumpWidget(harness());
      await tester.pump();
      await tester.pump();

      // espandi il pannello avanzato
      await tester.tap(find.text('Info Progetto & Opzioni Avanzate'));
      await tester.pump();
    });

    // area di lavoro attiva + disclaimer + azione reset visibili
    expect(find.text('Gestire lo Stress'), findsOneWidget);
    expect(find.text('Resetta tutti i dati'), findsOneWidget);
    expect(find.textContaining('archivio locale cifrato'), findsOneWidget);
  });
}
