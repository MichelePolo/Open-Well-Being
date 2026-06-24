import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/domain/models/mood_entry.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/domain/vocab/trigger_tag.dart';
import 'package:open_well_being/features/diary/mood_history_page.dart';
import 'package:open_well_being/l10n/app_localizations.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late MoodRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_diary');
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
        child: const MaterialApp(
          locale: Locale('it'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: MoodHistoryPage()),
        ),
      );

  testWidgets('senza voci mostra lo stato vuoto', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    expect(find.textContaining('appariranno qui'), findsOneWidget);
  });

  testWidgets('mostra le voci con umore, trigger e diario', (tester) async {
    await tester.runAsync(() async {
      await repo.add(MoodEntry.create(
        moodScore: MoodScore.good,
        triggers: [TriggerTag.work],
        journalNote: 'una nota di prova',
      ));
      await tester.pumpWidget(harness());
      await tester.pump();
    });
    await tester.pump();
    expect(find.text('Sereno'), findsOneWidget); // etichetta umore
    expect(find.text('Lavoro'), findsOneWidget); // chip trigger
    expect(find.textContaining('una nota di prova'), findsOneWidget); // estratto diario
  });

  testWidgets('toccando una voce si apre la schermata dettagli', (tester) async {
    await tester.runAsync(() async {
      await repo.add(MoodEntry.create(moodScore: MoodScore.no));
      await tester.pumpWidget(harness());
      await tester.pump();
    });
    await tester.pump();
    await tester.tap(find.text('Stanco')); // tap sulla card
    await tester.pumpAndSettle();
    // la schermata dettagli mostra la sezione trigger (in maiuscolo)
    expect(find.textContaining('FATTORI'), findsOneWidget);
  });
}
