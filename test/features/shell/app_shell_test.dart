import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/features/shell/app_shell.dart';

void main() {
  late Directory tmp;
  late Box<String> moodBox;
  late Box<String> habitBox;
  late MoodRepository repo;
  late HabitRepository habitRepo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_shell');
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
        child: const MaterialApp(home: AppShell()),
      );

  testWidgets('mostra 3 tab e parte dalla Home', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Chat'), findsWidgets);
    expect(find.text('Libreria'), findsWidgets);
    // Body iniziale = HomePage (mostra il check-in se non c'è un mood di oggi)
    expect(find.text('Come ti senti?'), findsOneWidget);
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

  testWidgets('header ha le icone Profilo e Statistiche (con tooltip)', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    expect(find.byTooltip('Profilo'), findsOneWidget);
    expect(find.byTooltip('Statistiche'), findsOneWidget);
  });

  testWidgets('toccando Statistiche si apre la pagina Progressi', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    await tester.tap(find.byTooltip('Statistiche'));
    await tester.pumpAndSettle();
    expect(find.text('Progressi'), findsOneWidget);
  });
}
