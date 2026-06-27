import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:integration_test/integration_test.dart';

import 'package:open_well_being/app/app_root.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/data/profile_repository.dart';
import 'package:open_well_being/core/theme/app_theme.dart';
import 'package:open_well_being/core/widgets/gradient_button.dart';
import 'package:open_well_being/features/learn/article_card.dart';
import 'package:open_well_being/l10n/app_localizations.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const locale = String.fromEnvironment('SHOT_LOCALE', defaultValue: 'it');

  testWidgets('App Store screenshots ($locale)', (WidgetTester tester) async {
    binding.platformDispatcher.localeTestValue = Locale(locale);

    // Hive in memoria (box non cifrato) per i tre repository reali.
    await Hive.initFlutter();
    final profileBox = await Hive.openBox<String>('profile_shot');
    final moodBox = await Hive.openBox<String>('mood_shot');
    final habitBox = await Hive.openBox<String>('habit_shot');
    await profileBox.clear();
    await moodBox.clear();
    await habitBox.clear();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider
              .overrideWithValue(ProfileRepository(profileBox)),
          moodRepositoryProvider.overrideWithValue(MoodRepository(moodBox)),
          habitRepositoryProvider.overrideWithValue(HabitRepository(habitBox)),
        ],
        // MaterialApp con `locale:` esplicito: l'override via localeTestValue
        // non basta a forzare la lingua di flutter_localizations sul simulatore.
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: const Locale(locale),
          onGenerateTitle: (ctx) => AppLocalizations.of(ctx)!.appTitle,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAppTheme(),
          home: const AppRoot(),
        ),
      ),
    );

    // Primo frame: l'app inizializza Hive / il provider appStart.
    await tester.pump(const Duration(seconds: 1));
    await _settle(tester);

    // Obbligatorio su iOS prima di catturare screenshot.
    await binding.convertFlutterSurfaceToImage();

    // ───────────────────────── Fase 1: Welcome + nome
    final nameField = find.byType(TextField);
    expect(nameField, findsOneWidget);
    await tester.enterText(nameField, locale == 'it' ? 'Giulia' : 'Julia');
    await _settle(tester);
    // Chiudi eventuale tastiera per uno screenshot pulito.
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _settle(tester);
    await binding.takeScreenshot('$locale-01-onboarding');

    // Avanza a Fase 2 tramite il GradientButton visibile.
    await _tapGradientButton(tester);
    await _settle(tester);

    // ───────────────────────── Fase 2: Obiettivi
    // Seleziona il primo obiettivo (primo InkWell nelle goal tile).
    final firstGoal = find.byType(InkWell).first;
    await tester.tap(firstGoal);
    await _settle(tester);
    await binding.takeScreenshot('$locale-02-goals');

    // Continua a Fase 3 (il GradientButton "Continua").
    await _tapGradientButton(tester);
    await _settle(tester);

    // ───────────────────────── Fase 3: Sync
    await binding.takeScreenshot('$locale-03-sync');

    // Procedi in locale → completa onboarding → AppShell (Home).
    await _tapGradientButton(tester);
    await _settle(tester);
    // Hive + provider invalidation: attendi che la Home compaia.
    await tester.pump(const Duration(seconds: 1));
    await _settle(tester);

    // ───────────────────────── Home
    await binding.takeScreenshot('$locale-04-home');

    // ───────────────────────── Library
    final libraryTab = find.byIcon(Icons.menu_book_outlined);
    expect(libraryTab, findsWidgets);
    await tester.tap(libraryTab.first);
    await _settle(tester);
    await binding.takeScreenshot('$locale-05-library');

    // ───────────────────────── Reader (prima card)
    final firstCard = find.byType(ArticleCard).first;
    expect(firstCard, findsOneWidget);
    await tester.tap(firstCard);
    await _settle(tester);
    await tester.pump(const Duration(milliseconds: 500));
    await _settle(tester);
    await binding.takeScreenshot('$locale-06-reader');
  });
}

/// pumpAndSettle robusto: tollera animazioni continue (es. gradienti) facendo
/// fallback a un pump fisso se settle va in timeout.
Future<void> _settle(WidgetTester tester) async {
  try {
    await tester.pumpAndSettle(const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate, const Duration(seconds: 10));
  } catch (_) {
    await tester.pump(const Duration(seconds: 1));
  }
}

/// Tocca l'unico GradientButton attualmente visibile.
Future<void> _tapGradientButton(WidgetTester tester) async {
  final btn = find.byType(GradientButton);
  expect(btn, findsWidgets);
  await tester.ensureVisible(btn.last);
  await _settle(tester);
  await tester.tap(btn.last, warnIfMissed: false);
}
