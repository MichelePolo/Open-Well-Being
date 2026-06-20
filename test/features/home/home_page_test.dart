import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/domain/models/mood_entry.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/features/home/home_page.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late MoodRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_home');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('mood_logs');
    repo = MoodRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  Widget harness() => ProviderScope(
        overrides: [moodRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: Scaffold(body: HomePage())),
      );

  testWidgets('senza mood di oggi mostra il check-in', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    expect(find.text('Come ti senti?'), findsOneWidget);
    expect(find.textContaining('Suggerimento'), findsOneWidget);
  });

  testWidgets('con un mood di oggi mostra il riepilogo', (tester) async {
    await tester.runAsync(() async {
      await repo.add(MoodEntry.create(moodScore: MoodScore.good));
      await tester.pumpWidget(harness());
      await tester.pump();
    });
    await tester.pump();
    expect(find.textContaining('Umore di oggi'), findsOneWidget);
  });
}
