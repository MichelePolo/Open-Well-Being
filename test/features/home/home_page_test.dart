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
import 'package:open_well_being/features/home/home_page.dart';
import 'package:open_well_being/features/learn/article_card.dart';
import 'package:open_well_being/features/learn/article_reader_page.dart';

void main() {
  late Directory tmp;
  late Box<String> moodBox;
  late Box<String> habitBox;
  late MoodRepository repo;
  late HabitRepository habitRepo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_home');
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

  Widget harness() => ProviderScope(
        overrides: [
          moodRepositoryProvider.overrideWithValue(repo),
          habitRepositoryProvider.overrideWithValue(habitRepo),
        ],
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: Scaffold(body: HomePage())),
      );

  testWidgets('senza mood di oggi mostra il check-in', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    expect(find.text('WELLNESS DIARY'), findsOneWidget); // badge
    expect(find.text('Come ti senti oggi?'), findsOneWidget);
    expect(find.textContaining('Suggerimento'), findsOneWidget);
  });

  testWidgets('con un mood di oggi il check-in resta editabile + Aggiungi dettagli',
      (tester) async {
    await tester.runAsync(() async {
      await repo.add(MoodEntry.create(moodScore: MoodScore.good));
      await tester.pumpWidget(harness());
      await tester.pump();
    });
    await tester.pump();
    // il check-in resta montato (icone umore) e mostra il tasto dettagli
    expect(find.bySemanticsLabel('Sereno'), findsOneWidget);
    expect(find.textContaining('Aggiungi dettagli'), findsOneWidget);
  });

  testWidgets('la Home mostra la checklist delle abitudini', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    expect(find.text('Abitudini di Oggi'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets('la card suggerimento apre il lettore', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    // l'anteprima del suggerimento (ArticleCard) è cliccabile
    await tester.tap(find.byType(ArticleCard));
    await tester.pumpAndSettle();
    // si apre un ArticleReaderPage
    expect(find.byType(ArticleReaderPage, skipOffstage: false), findsOneWidget);
  });

  testWidgets('check-in basso nella Home: MoodCheckIn resta e mostra banner + Aggiungi dettagli', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(harness());
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Stanco')); // umore basso
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    expect(find.text('Come ti senti oggi?'), findsOneWidget); // MoodCheckIn ANCORA montato
    expect(find.textContaining('Eliza'), findsOneWidget); // banner low-mood
    expect(find.textContaining('Aggiungi dettagli'), findsOneWidget);
  });
}
