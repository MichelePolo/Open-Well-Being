import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/data/profile_repository.dart';
import 'package:open_well_being/features/settings/info_page.dart';
import 'package:open_well_being/features/settings/settings_page.dart';

void main() {
  late Directory tmp;
  late Box<String> moodBox, habitBox, profileBox;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_settings');
    Hive.init(tmp.path);
    moodBox = await Hive.openBox<String>('mood_logs');
    habitBox = await Hive.openBox<String>('habit_tracker');
    profileBox = await Hive.openBox<String>('user_profile');
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  testWidgets('mostra Impostazioni e apre Info sul Progetto', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          profileRepositoryProvider
              .overrideWithValue(ProfileRepository(profileBox)),
        ],
        child: const MaterialApp(home: SettingsPage()),
      ));
      await tester.pump();
    });
    await tester.pump();
    expect(find.text('Impostazioni'), findsOneWidget);
    await tester.tap(find.text('Info sul Progetto'));
    await tester.pumpAndSettle();
    expect(find.byType(InfoPage), findsOneWidget);
  });

  testWidgets('SwitchListTile Notifiche è visibile', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          profileRepositoryProvider
              .overrideWithValue(ProfileRepository(profileBox)),
        ],
        child: const MaterialApp(home: SettingsPage()),
      ));
      await tester.pump();
    });
    await tester.pump();
    expect(find.text('Notifiche'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsOneWidget);
  });

  testWidgets('Esporta i miei dati è visibile', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          profileRepositoryProvider
              .overrideWithValue(ProfileRepository(profileBox)),
          moodRepositoryProvider.overrideWithValue(MoodRepository(moodBox)),
          habitRepositoryProvider
              .overrideWithValue(HabitRepository(habitBox)),
        ],
        child: const MaterialApp(home: SettingsPage()),
      ));
      await tester.pump();
    });
    await tester.pump();
    expect(find.text('Esporta i miei dati'), findsOneWidget);
  });

  testWidgets(
      'selezionando BYO-key compare avviso consenso e preferenza viene salvata',
      (tester) async {
    await tester.runAsync(() async {
      final repo = ProfileRepository(profileBox);
      await repo.loadOrCreateGuest();

      await tester.pumpWidget(ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MaterialApp(home: SettingsPage()),
      ));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();

      // BYO-key option must be visible
      expect(find.text('Usa la mia chiave (BYO)'), findsOneWidget);
      // Consent warning should NOT be visible yet (on_device is selected)
      expect(find.textContaining('fuori dal tuo dispositivo'), findsNothing);

      // Tap the BYO-key option
      await tester.tap(find.text('Usa la mia chiave (BYO)'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();

      // Consent warning must appear
      expect(find.textContaining('fuori dal tuo dispositivo'), findsOneWidget);

      // Preference must be persisted
      final saved = await repo.loadOrCreateGuest();
      expect(saved.aiProviderId, 'byo_key');
    });
  });

  testWidgets(
      'Cancella tutti i dati mostra dialog di conferma e poi svuota i box',
      (tester) async {
    await tester.runAsync(() async {
      // Seed a profile so the box is not empty before delete
      await ProfileRepository(profileBox).loadOrCreateGuest();

      await tester.pumpWidget(ProviderScope(
        overrides: [
          profileRepositoryProvider
              .overrideWithValue(ProfileRepository(profileBox)),
          moodRepositoryProvider.overrideWithValue(MoodRepository(moodBox)),
          habitRepositoryProvider
              .overrideWithValue(HabitRepository(habitBox)),
        ],
        child: const MaterialApp(home: SettingsPage()),
      ));
      await tester.pump();
      // Let _loadProfile() complete
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();

      await tester.tap(find.text('Cancella tutti i dati'));
      await tester.pump();

      // Confirmation dialog should appear
      expect(find.byType(AlertDialog), findsOneWidget);

      // Tap confirm and let async deleteAll complete
      await tester.tap(find.text('Elimina'));
      await tester.pump();
      // Give real time for the showDialog Future to resolve and deleteAll() to complete
      await Future<void>.delayed(const Duration(milliseconds: 1000));
      await tester.pump();

      // Boxes should be empty after deleteAll (check inside runAsync where real async completed)
      expect(moodBox.isEmpty, true);
      expect(habitBox.isEmpty, true);
      expect(profileBox.isEmpty, true);
    });
  });
}
