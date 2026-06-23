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

  Habit daily(String id, String title) => Habit(
        habitId: id,
        title: title,
        category: HabitCategory.body,
        frequency: HabitFrequency.daily,
        daysOfWeek: const {},
        createdAt: DateTime.utc(2026, 6, 1),
        reminderEnabled: false,
        reminderTime: null,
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
home: Scaffold(body: HabitChecklist())),
      );

  testWidgets('mostra anche le abitudini con giorni scelti non previsti oggi', (tester) async {
    // un giorno della settimana diverso da oggi (i "giorni scelti" non devono
    // più nascondere l'abitudine: valgono solo per i promemoria).
    final notToday = {DateTime.now().weekday % 7 + 1};
    await tester.runAsync(() async {
      await repo.upsert(custom('h3', 'Yoga', notToday));
      await tester.pumpWidget(harness());
      await tester.pump();
    });
    await tester.pump();
    expect(find.text('Yoga'), findsOneWidget);
  });

  testWidgets('mostra le abitudini di oggi', (tester) async {
    await tester.runAsync(() async {
      await repo.upsert(daily('h1', 'Bere acqua'));
      await repo.upsert(daily('h2', 'Meditazione'));
      await tester.pumpWidget(harness());
      await tester.pump();
    });
    await tester.pump();
    expect(find.text('Bere acqua'), findsOneWidget);
    expect(find.text('Meditazione'), findsOneWidget);
  });

  testWidgets('completate in sezione separata e ingrigita; da fare in evidenza', (tester) async {
    await tester.runAsync(() async {
      await repo.upsert(daily('h1', 'Bere acqua')); // da fare
      await repo.upsert(daily('h2', 'Meditazione'));
      await repo.setCompletion('h2', DateTime.now(), true); // completata
      await tester.pumpWidget(harness());
      await tester.pump();
    });
    await tester.pump();

    // due sezioni accordion
    expect(find.textContaining('Da fare'), findsOneWidget);
    expect(find.textContaining('Completate'), findsOneWidget);
    // "Da fare" espansa: la non-completata è visibile
    expect(find.text('Bere acqua'), findsOneWidget);
    // "Completate" collassata: la completata appare solo dopo l'espansione
    expect(find.text('Meditazione'), findsNothing);
    await tester.tap(find.textContaining('Completate'));
    await tester.pumpAndSettle();
    expect(find.text('Meditazione'), findsOneWidget);
    // ...ed è ingrigita/barrata
    final completed = tester.widget<Text>(find.text('Meditazione'));
    expect(completed.style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('intestazioni: "Da fare" col colore app, "Completate" ingrigita', (tester) async {
    await tester.runAsync(() async {
      await repo.upsert(daily('h1', 'Bere acqua')); // da fare
      await repo.upsert(daily('h2', 'Meditazione'));
      await repo.setCompletion('h2', DateTime.now(), true); // completata
      await tester.pumpWidget(harness());
      await tester.pump();
    });
    await tester.pump();

    final ctx = tester.element(find.byType(HabitChecklist));
    final scheme = Theme.of(ctx).colorScheme;
    final disabled = Theme.of(ctx).disabledColor;
    expect(tester.widget<Text>(find.text('Da fare · 1')).style?.color, scheme.primary);
    expect(tester.widget<Text>(find.text('Completate · 1')).style?.color, disabled);
  });

  testWidgets('spuntare una abitudine la segna completata oggi', (tester) async {
    await tester.runAsync(() async {
      await repo.upsert(daily('h1', 'Bere acqua'));
      await tester.pumpWidget(harness());
      await tester.pump();
      await tester.tap(find.byType(Checkbox).first);
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    final reread = HabitRepository(box).getById('h1');
    expect(reread!.history[dateKey(DateTime.now())], true);
  });

  testWidgets('mostra il bottone aggiungi abitudine', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    expect(find.text('Aggiungi abitudine'), findsOneWidget);
  });

  testWidgets('si aggiorna quando il refresh tick cambia', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(harness());
      await tester.pump();
      // aggiungo un'abitudine DOPO il primo render
      await repo.upsert(daily('h1', 'Bere acqua'));
      // bump del tick tramite il container del widget
      final ctx = tester.element(find.byType(HabitChecklist));
      final container = ProviderScope.containerOf(ctx);
      container.read(refreshTickProvider.notifier).state++;
      await tester.pump();
    });
    await tester.pump();
    expect(find.text('Bere acqua'), findsOneWidget);
  });
}
