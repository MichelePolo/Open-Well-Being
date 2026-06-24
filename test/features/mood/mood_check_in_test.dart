import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/l10n/app_localizations.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/domain/models/mood_entry.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/features/mood/mood_check_in.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late MoodRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_moodci');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('mood_logs');
    repo = MoodRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  Widget harness({VoidCallback? onTalk}) => ProviderScope(
        overrides: [moodRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('it'),
home: Scaffold(body: MoodCheckIn(onTalkToEliza: onTalk))),
      );

  testWidgets('tap su uno stato salva un MoodEntry e mostra conferma', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(harness());
      await tester.tap(find.bySemanticsLabel('Sereno'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    final all = MoodRepository(box).getInRange(DateTime(2000), DateTime(2100));
    expect(all.length, 1);
    expect(all.first.moodScore, MoodScore.good);
    expect(find.textContaining('Umore registrato'), findsOneWidget);
  });

  testWidgets('umore basso mostra il banner verso Eliza', (tester) async {
    var tapped = false;
    await tester.runAsync(() async {
      await tester.pumpWidget(harness(onTalk: () => tapped = true));
      await tester.tap(find.bySemanticsLabel('Stanco'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    expect(find.textContaining('Eliza'), findsOneWidget);
    await tester.tap(find.textContaining('Eliza'));
    await tester.pump();
    expect(tapped, true);
  });

  testWidgets('umore alto NON mostra il banner', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(harness());
      await tester.tap(find.bySemanticsLabel('Felice'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    expect(find.textContaining('Eliza'), findsNothing);
  });

  testWidgets('dopo il check-in mostra "Aggiungi dettagli"', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(harness());
      await tester.tap(find.bySemanticsLabel('Sereno'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    expect(find.textContaining('Aggiungi dettagli'), findsOneWidget);
  });

  Widget harnessWith(MoodEntry initial) => ProviderScope(
        overrides: [moodRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('it'),
            home: Scaffold(body: MoodCheckIn(initial: initial))),
      );

  testWidgets('con initial mostra subito "Aggiungi dettagli" (editabile)', (tester) async {
    final e = MoodEntry.create(moodScore: MoodScore.good);
    await tester.runAsync(() async {
      await repo.add(e);
      await tester.pumpWidget(harnessWith(e));
      await tester.pump();
    });
    await tester.pump();
    expect(find.textContaining('Aggiungi dettagli'), findsOneWidget);
  });

  testWidgets('re-tap su un altro umore AGGIORNA la stessa entry (no duplicati)',
      (tester) async {
    final e = MoodEntry.create(moodScore: MoodScore.good);
    await tester.runAsync(() async {
      await repo.add(e);
      await tester.pumpWidget(harnessWith(e));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Teso')); // cambia umore
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    final all = MoodRepository(box).getInRange(DateTime(2000), DateTime(2100));
    expect(all.length, 1); // aggiornata, non duplicata
    expect(all.first.logId, e.logId);
    expect(all.first.moodScore, MoodScore.bad); // "Teso" = bad
  });
}
