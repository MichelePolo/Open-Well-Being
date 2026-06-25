import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/l10n/app_localizations.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/core/util/dates.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/domain/models/habit.dart';
import 'package:open_well_being/domain/schema.dart';
import 'package:open_well_being/domain/vocab/habit_enums.dart';
import 'package:open_well_being/features/habits/habit_checklist.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late HabitRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_checklist');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('habit_tracker');
    repo = HabitRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  Habit daily(String id, String title, {bool reminder = false, String? time}) => Habit(
        habitId: id,
        title: title,
        category: HabitCategory.body,
        frequency: HabitFrequency.daily,
        daysOfWeek: const {},
        createdAt: DateTime.utc(2026, 6, 1),
        reminderEnabled: reminder,
        reminderTime: time,
        history: const {},
        schemaVersion: kSchemaVersion,
      );

  Habit custom(String id, String title, Set<int> days) => Habit(
        habitId: id,
        title: title,
        category: HabitCategory.body,
        frequency: HabitFrequency.custom,
        daysOfWeek: days,
        createdAt: DateTime.utc(2026, 6, 1),
        reminderEnabled: false,
        reminderTime: null,
        history: const {},
        schemaVersion: kSchemaVersion,
      );

  Widget harness() => ProviderScope(
        overrides: [habitRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('it'),
            home: Scaffold(body: SingleChildScrollView(child: HabitChecklist()))),
      );

  testWidgets('header "Abitudini di Oggi" + badge ROUTINE + bottone "+"', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    expect(find.text('Abitudini di Oggi'), findsOneWidget);
    expect(find.text('ROUTINE'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets('mostra tutte le abitudini (anche giorni scelti non di oggi)', (tester) async {
    final notToday = {DateTime.now().weekday % 7 + 1};
    await tester.runAsync(() async {
      await repo.upsert(daily('h1', 'Bere acqua'));
      await repo.upsert(daily('h2', 'Meditazione'));
      await repo.upsert(custom('h3', 'Yoga', notToday));
      await tester.pumpWidget(harness());
      await tester.pump();
    });
    await tester.pump();
    expect(find.text('Bere acqua'), findsOneWidget);
    expect(find.text('Meditazione'), findsOneWidget);
    expect(find.text('Yoga'), findsOneWidget);
  });

  testWidgets('una abitudine completata è barrata', (tester) async {
    await tester.runAsync(() async {
      await repo.upsert(daily('h2', 'Meditazione'));
      await repo.setCompletion('h2', DateTime.now(), true);
      await tester.pumpWidget(harness());
      await tester.pump();
    });
    await tester.pump();
    final txt = tester.widget<Text>(find.text('Meditazione'));
    expect(txt.style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('mostra il promemoria quando presente', (tester) async {
    await tester.runAsync(() async {
      await repo.upsert(daily('h1', 'Bere acqua', reminder: true, time: '08:00'));
      await tester.pumpWidget(harness());
      await tester.pump();
    });
    await tester.pump();
    expect(find.textContaining('08:00'), findsOneWidget);
  });

  testWidgets('toccando una card la segna completata oggi', (tester) async {
    await tester.runAsync(() async {
      await repo.upsert(daily('h1', 'Bere acqua'));
      await tester.pumpWidget(harness());
      await tester.pump();
      await tester.tap(find.text('Bere acqua'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    final reread = HabitRepository(box).getById('h1');
    expect(reread!.history[dateKey(DateTime.now())], true);
  });

  testWidgets('si aggiorna quando il refresh tick cambia', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(harness());
      await tester.pump();
      await repo.upsert(daily('h1', 'Bere acqua'));
      final ctx = tester.element(find.byType(HabitChecklist));
      final container = ProviderScope.containerOf(ctx);
      container.read(refreshTickProvider.notifier).state++;
      await tester.pump();
    });
    await tester.pump();
    expect(find.text('Bere acqua'), findsOneWidget);
  });
}
