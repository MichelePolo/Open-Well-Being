import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/l10n/app_localizations.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/data/profile_repository.dart';
import 'package:open_well_being/features/chat/llm_engine.dart';
import 'package:open_well_being/features/chat/ai_provider.dart';
import 'package:open_well_being/features/settings/info_page.dart';
import 'package:open_well_being/features/settings/settings_page.dart';

/// Fake LLM engine che simula un download con progresso e poi diventa ready.
class _FakeLlmEngine implements LlmEngine {
  @override
  LlmModelStatus get status => LlmModelStatus.absent;

  @override
  Future<void> downloadModel({void Function(double progress)? onProgress}) async {
    onProgress?.call(0.5);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    onProgress?.call(1.0);
  }

  @override
  Future<String> generate({
    required String system,
    required List<ChatTurn> history,
    required String message,
  }) async =>
      throw UnsupportedError('not used in tests');
}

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
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: SettingsPage()),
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
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: SettingsPage()),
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
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: SettingsPage()),
      ));
      await tester.pump();
    });
    await tester.pump();
    // La lista è scrollabile (lazy): porta in vista la voce di esportazione.
    await tester.scrollUntilVisible(
      find.text('Esporta i miei dati'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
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
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: SettingsPage()),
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
      'sezione AI: mostra stato modello e bottone download; dopo tap diventa pronto',
      (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          profileRepositoryProvider
              .overrideWithValue(ProfileRepository(profileBox)),
          llmEngineProvider.overrideWithValue(_FakeLlmEngine()),
        ],
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: SettingsPage()),
      ));
      await tester.pump();
      // Let _loadProfile() complete
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();

      // Initial state: model absent → label + download button + avviso dimensione
      expect(find.text('Modello non scaricato'), findsOneWidget);
      expect(find.text('Scarica modello AI'), findsOneWidget);
      expect(find.textContaining('GB'), findsOneWidget); // avviso peso download
      expect(find.text('Modello pronto'), findsNothing);

      // Tap download button
      await tester.tap(find.text('Scarica modello AI'));
      await tester.pump();

      // Let the fake download complete
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();

      // After download: model ready → label changes, button gone
      expect(find.text('Modello pronto'), findsOneWidget);
      expect(find.text('Scarica modello AI'), findsNothing);
    });
  });

  testWidgets(
      'Cancella tutti i dati mostra dialog di conferma e poi svuota i box',
      (tester) async {
    // viewport alto: la lista delle impostazioni costruisce anche le voci in fondo
    tester.view.physicalSize = const Size(1000, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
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
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: SettingsPage()),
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
      // Attesa basata su condizione: deleteAll è async (niente delay fisso).
      for (var i = 0; i < 100 && profileBox.isNotEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      await tester.pump();

      // Boxes should be empty after deleteAll (check inside runAsync where real async completed)
      expect(moodBox.isEmpty, true);
      expect(habitBox.isEmpty, true);
      expect(profileBox.isEmpty, true);
    });
  });
}
