import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/l10n/app_localizations.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/core/notifications/notification_scheduler.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/domain/models/habit.dart';
import 'package:open_well_being/domain/vocab/habit_enums.dart';
import 'package:open_well_being/features/habits/add_habit_screen.dart';

class _FakeScheduler implements NotificationScheduler {
  final List<String> scheduled = [];
  @override
  Future<bool> ensurePermission() async => true;
  @override
  Future<void> openNotificationSettings() async {}
  @override
  Future<void> scheduleHabitReminder(Habit habit) async => scheduled.add(habit.habitId);
  @override
  Future<void> cancelHabitReminder(String habitId) async {}
}

/// Simula un fallimento della schedulazione (come capita su alcuni device).
class _ThrowingScheduler implements NotificationScheduler {
  @override
  Future<bool> ensurePermission() async => true;
  @override
  Future<void> openNotificationSettings() async {}
  @override
  Future<void> scheduleHabitReminder(Habit habit) async =>
      throw Exception('schedulazione notifica fallita');
  @override
  Future<void> cancelHabitReminder(String habitId) async {}
}

/// Simula il diniego del permesso notifiche (utente tocca "Non consentire").
class _DenyingScheduler implements NotificationScheduler {
  final List<String> scheduled = [];
  bool settingsOpened = false;
  @override
  Future<bool> ensurePermission() async => false;
  @override
  Future<void> openNotificationSettings() async => settingsOpened = true;
  @override
  Future<void> scheduleHabitReminder(Habit habit) async => scheduled.add(habit.habitId);
  @override
  Future<void> cancelHabitReminder(String habitId) async {}
}

void main() {
  late Directory tmp;
  late Box<String> box;
  late HabitRepository repo;
  late _FakeScheduler scheduler;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_addhabit');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('habit_tracker');
    repo = HabitRepository(box);
    scheduler = _FakeScheduler();
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  testWidgets('crea abitudine con promemoria e la schedula', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repo),
          notificationSchedulerProvider.overrideWithValue(scheduler),
        ],
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: Scaffold(body: AddHabitScreen())),
      ));
      await tester.enterText(find.byType(TextField), 'Bere acqua');
      await tester.tap(find.text('Corpo'));
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await tester.pump();
      await tester.tap(find.text('Salva'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });

    final all = HabitRepository(box).getAll();
    expect(all.length, 1);
    expect(all.first.title, 'Bere acqua');
    expect(all.first.reminderEnabled, true);
    expect(scheduler.scheduled, contains(all.first.habitId));
  });

  testWidgets('con promemoria: se la schedulazione fallisce, torna comunque alla Home', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repo),
          notificationSchedulerProvider.overrideWithValue(_ThrowingScheduler()),
        ],
        child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('it'),

          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => Navigator.of(ctx).push(
                  MaterialPageRoute(
                    builder: (_) => const Scaffold(body: AddHabitScreen()),
                  ),
                ),
                child: const Text('apri'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('apri'));
      await tester.pumpAndSettle();
      expect(find.byType(AddHabitScreen), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Bere acqua');
      await tester.tap(find.byType(Switch)); // promemoria ON
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await tester.pump();
      await tester.tap(find.text('Salva'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
    });

    // La schermata si è chiusa nonostante la schedulazione fallita...
    expect(find.byType(AddHabitScreen), findsNothing);
    // ...e l'abitudine è comunque salvata.
    expect(HabitRepository(box).getAll().length, 1);
  });

  testWidgets('attivando il promemoria senza permesso: switch OFF + avviso', (tester) async {
    final denying = _DenyingScheduler();
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repo),
          notificationSchedulerProvider.overrideWithValue(denying),
        ],
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: Scaffold(body: AddHabitScreen())),
      ));
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await tester.pump();
    });

    // lo switch è tornato OFF (permesso negato)...
    expect(tester.widget<Switch>(find.byType(Switch)).value, false);
    // ...e viene mostrato l'avviso che rimanda al permesso.
    expect(find.textContaining('permesso notifiche'), findsOneWidget);
    // ...con un'azione "Impostazioni" che apre le impostazioni notifiche.
    expect(find.text('Impostazioni'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 750)); // entrata SnackBar
    await tester.runAsync(() async {
      await tester.tap(find.text('Impostazioni'));
      await tester.pump();
    });
    expect(denying.settingsOpened, true);
  });

  testWidgets('giorni scelti con tastiera aperta: form scrollabile, Salva resta usabile', (tester) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repo),
          notificationSchedulerProvider.overrideWithValue(scheduler),
        ],
        child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('it'),

          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(viewInsets: const EdgeInsets.only(bottom: 260)),
              child: const Scaffold(body: SafeArea(child: AddHabitScreen())),
            ),
          ),
        ),
      ));
      await tester.enterText(find.byType(TextField), 'Meditare');
      await tester.tap(find.text('Giorni scelti'));
      await tester.pump();
      await tester.tap(find.text('Lun'));
      await tester.pump();
    });
    expect(tester.takeException(), isNull); // niente RenderFlex overflow
    await tester.runAsync(() async {
      await tester.ensureVisible(find.text('Salva'));
      await tester.tap(find.text('Salva'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    expect(HabitRepository(box).getAll().length, 1);
  });

  testWidgets('promemoria: mostra l\'orario e permette di sceglierlo', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repo),
          notificationSchedulerProvider.overrideWithValue(scheduler),
        ],
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: Scaffold(body: AddHabitScreen())),
      ));
      await tester.enterText(find.byType(TextField), 'Bere acqua');
      await tester.tap(find.byType(Switch)); // promemoria ON
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await tester.pump();
    });
    // riga orario con default 09:00
    expect(find.textContaining('09:00'), findsOneWidget);
    // apre il time picker e conferma (mantiene 09:00)
    await tester.tap(find.textContaining('09:00'));
    await tester.pumpAndSettle();
    expect(find.text('OK'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    // salva: l'orario scelto viene persistito
    await tester.runAsync(() async {
      await tester.tap(find.text('Salva'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    expect(HabitRepository(box).getAll().first.reminderTime, '09:00');
  });

  testWidgets('non salva con titolo vuoto', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repo),
          notificationSchedulerProvider.overrideWithValue(scheduler),
        ],
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: Scaffold(body: AddHabitScreen())),
      ));
      // nessun titolo inserito
      await tester.tap(find.text('Salva'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    expect(HabitRepository(box).getAll(), isEmpty);
  });

  testWidgets('salva con frequenza custom e giorni scelti', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repo),
          notificationSchedulerProvider.overrideWithValue(scheduler),
        ],
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: Scaffold(body: AddHabitScreen())),
      ));
      await tester.enterText(find.byType(TextField), 'Meditare');
      await tester.tap(find.text('Giorni scelti'));
      await tester.pump();
      await tester.tap(find.text('Lun'));
      await tester.pump();
      await tester.tap(find.text('Mer'));
      await tester.pump();
      await tester.tap(find.text('Salva'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });

    final all = HabitRepository(box).getAll();
    expect(all.length, 1);
    expect(all.first.frequency, HabitFrequency.custom);
    expect(all.first.daysOfWeek, {1, 3});
  });
}
