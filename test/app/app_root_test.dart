import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/app_root.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/l10n/app_localizations.dart';

void main() {
  late Directory tmp;
  late Box<String> moodBox;
  late Box<String> habitBox;
  late MoodRepository repo;
  late HabitRepository habitRepo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_app_root');
    Hive.init(tmp.path);
    moodBox = await Hive.openBox<String>('mood_logs');
    habitBox = await Hive.openBox<String>('habit_tracker');
    repo = MoodRepository(moodBox);
    habitRepo = HabitRepository(habitBox);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  testWidgets('profilo nuovo (onboarding non fatto) -> mostra Onboarding', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        appStartProvider.overrideWith((_) async => false),
        moodRepositoryProvider.overrideWithValue(repo),
        habitRepositoryProvider.overrideWithValue(habitRepo),
      ],
      child: const MaterialApp(
        locale: Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AppRoot(),
      ),
    ));
    // prima pump: stato loading; seconda pump: FutureProvider risolto
    await tester.pump();
    await tester.pump();
    expect(find.text('Iniziamo l\'esplorazione'), findsOneWidget); // schermata di benvenuto
  });

  testWidgets('onboarding completato -> mostra AppShell', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        appStartProvider.overrideWith((_) async => true),
        moodRepositoryProvider.overrideWithValue(repo),
        habitRepositoryProvider.overrideWithValue(habitRepo),
      ],
      child: const MaterialApp(
        locale: Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AppRoot(),
      ),
    ));
    // prima pump: stato loading; seconda pump: FutureProvider risolto
    await tester.pump();
    await tester.pump();
    expect(find.text('Libreria'), findsWidgets); // bottom nav dell'AppShell
  });
}
