import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/l10n/app_localizations.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/domain/models/mood_entry.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/features/stats/stats_page.dart';

void main() {
  late Directory tmp;
  late Box<String> moodBox;
  late Box<String> habitBox;
  late MoodRepository moodRepo;
  late HabitRepository habitRepo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_stats');
    Hive.init(tmp.path);
    moodBox = await Hive.openBox<String>('mood_logs');
    habitBox = await Hive.openBox<String>('habit_tracker');
    moodRepo = MoodRepository(moodBox);
    habitRepo = HabitRepository(habitBox);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  Widget harness() => ProviderScope(
        overrides: [
          moodRepositoryProvider.overrideWithValue(moodRepo),
          habitRepositoryProvider.overrideWithValue(habitRepo),
        ],
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: StatsPage()),
      );

  testWidgets('mostra le sezioni progressi', (tester) async {
    await tester.runAsync(() async {
      await moodRepo.add(MoodEntry.create(moodScore: MoodScore.good));
      await tester.pumpWidget(harness());
      await tester.pump();
    });
    await tester.pump();
    expect(find.text('Andamento dell\'umore'), findsOneWidget);
    expect(find.textContaining('Streak'), findsOneWidget);
  });

  testWidgets('cambiare periodo non lancia errori', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(harness());
      await tester.pump();
    });
    await tester.tap(find.text('Mese'));
    await tester.pump();
    expect(find.text('Andamento dell\'umore'), findsOneWidget);
  });
}
