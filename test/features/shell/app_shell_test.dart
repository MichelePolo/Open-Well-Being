import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/data/profile_repository.dart';
import 'package:open_well_being/domain/models/user_profile.dart';
import 'package:open_well_being/features/chat/ai_provider.dart';
import 'package:open_well_being/features/chat/gemma_model_controller.dart';
import 'package:open_well_being/features/chat/llm_engine.dart';
import 'package:open_well_being/features/shell/app_shell.dart';
import 'package:open_well_being/l10n/app_localizations.dart';

/// AI finta: risposta fissa (basta per testare l'UI della chat).
class _FakeAi implements AIProvider {
  @override
  Future<AiReply> reply(String userMessage, List<ChatTurn> history,
          {String? userContext}) async =>
      const AiReply('ok');
}

/// Modello "pronto" così l'input chat è abilitato nei test.
final _adultProfile = UserProfile.guest().copyWith(birthDate: DateTime(1990, 1, 1));

class _ReadyModel extends GemmaModelController {
  @override
  GemmaModelState build() =>
      const GemmaModelState(status: LlmModelStatus.ready, progress: 1);
}

void main() {
  late Directory tmp;
  late Box<String> moodBox;
  late Box<String> habitBox;
  late Box<String> profileBox;
  late MoodRepository repo;
  late HabitRepository habitRepo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_shell');
    Hive.init(tmp.path);
    moodBox = await Hive.openBox<String>('mood_logs');
    habitBox = await Hive.openBox<String>('habit_tracker');
    profileBox = await Hive.openBox<String>('user_profile');
    repo = MoodRepository(moodBox);
    habitRepo = HabitRepository(habitBox);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  Widget harness() => ProviderScope(
        overrides: [
          moodRepositoryProvider.overrideWithValue(repo),
          habitRepositoryProvider.overrideWithValue(habitRepo),
          // La chat (montata in IndexedStack) legge il profilo per il gate età.
          currentProfileProvider
              .overrideWith((ref) => SynchronousFuture<UserProfile>(_adultProfile)),
        ],
        child: const MaterialApp(
          locale: Locale('it'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppShell(),
        ),
      );

  testWidgets('mostra 4 tab e parte dalla Home', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Chat'), findsWidgets);
    expect(find.text('Libreria'), findsWidgets);
    expect(find.text('Diario'), findsWidgets);
    // Body iniziale = HomePage (mostra il check-in se non c'è un mood di oggi)
    expect(find.text('Come ti senti oggi?'), findsOneWidget);
  });

  testWidgets('toccando Diario cambia il body (stato vuoto)', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    await tester.tap(find.text('Diario'));
    await tester.pumpAndSettle();
    expect(find.textContaining('appariranno qui'), findsOneWidget);
  });

  testWidgets('lo stato della chat persiste cambiando tab', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        moodRepositoryProvider.overrideWithValue(repo),
        habitRepositoryProvider.overrideWithValue(habitRepo),
        aiProviderProvider.overrideWithValue(_FakeAi()),
        gemmaModelControllerProvider.overrideWith(_ReadyModel.new),
        currentProfileProvider.overrideWith(
            (ref) => SynchronousFuture<UserProfile>(_adultProfile)),
      ],
      child: const MaterialApp(
        locale: Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AppShell(),
      ),
    ));
    await tester.pump();
    // vai in Chat e invia un messaggio
    await tester.tap(find.byIcon(Icons.chat_bubble_outline));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ciao eliza');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    expect(find.text('ciao eliza'), findsOneWidget);
    // cambia tab e torna: il messaggio deve essere ancora lì
    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chat_bubble_outline));
    await tester.pumpAndSettle();
    expect(find.text('ciao eliza'), findsOneWidget);
  });

  testWidgets('toccando Libreria cambia il body', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    await tester.tap(find.text('Libreria'));
    await tester.pumpAndSettle();
    expect(find.text('Tutti'), findsOneWidget);
  });

  testWidgets('tab Libreria mostra una sola AppBar (no doppia AppBar)', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    await tester.tap(find.text('Libreria'));
    await tester.pumpAndSettle();
    expect(find.byType(AppBar), findsOneWidget); // niente doppia AppBar
  });

  testWidgets('header ha le icone Impostazioni e Statistiche (con tooltip)', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    expect(find.byTooltip('Impostazioni'), findsOneWidget);
    expect(find.byTooltip('Statistiche'), findsOneWidget);
  });

  testWidgets('toccando Statistiche si apre la pagina Progressi', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    await tester.tap(find.byTooltip('Statistiche'));
    await tester.pumpAndSettle();
    expect(find.text('Progressi'), findsOneWidget);
  });

  testWidgets('toccando Impostazioni apre la pagina Impostazioni', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          moodRepositoryProvider.overrideWithValue(repo),
          habitRepositoryProvider.overrideWithValue(habitRepo),
          profileRepositoryProvider
              .overrideWithValue(ProfileRepository(profileBox)),
        ],
        child: const MaterialApp(
          locale: Locale('it'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppShell(),
        ),
      ));
      await tester.pump();
      await tester.tap(find.byTooltip('Impostazioni'));
      await tester.pump();
      // Wait for SettingsPage._loadProfile() async Hive I/O to complete
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await tester.pump();
    });
    expect(find.text('Impostazioni'), findsOneWidget);
  });
}
