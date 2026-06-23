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
import 'package:open_well_being/domain/vocab/trigger_tag.dart';
import 'package:open_well_being/features/mood/add_details_screen.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late MoodRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_details');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('mood_logs');
    repo = MoodRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  testWidgets('salva mood con trigger e nota, poi pop(true)', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [moodRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),

          home: Scaffold(body: AddDetailsScreen(moodScore: MoodScore.no)),
        ),
      ));
      await tester.tap(find.text('Lavoro'));
      await tester.enterText(find.byType(TextField), 'giornata pesante');
      await tester.tap(find.text('Salva'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });

    final all = MoodRepository(box).getInRange(DateTime(2000), DateTime(2100));
    expect(all.length, 1);
    expect(all.first.triggers, contains(TriggerTag.work));
    expect(all.first.journalNote, 'giornata pesante');
  });

  testWidgets('con existingLogId aggiorna l\'entry esistente (no duplicati)', (tester) async {
    final entry = MoodEntry.create(moodScore: MoodScore.no);
    await tester.runAsync(() async {
      await repo.add(entry); // entry iniziale del check-in
      await tester.pumpWidget(ProviderScope(
        overrides: [moodRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('it'),

          home: Scaffold(
            body: AddDetailsScreen(moodScore: MoodScore.no, existingLogId: entry.logId),
          ),
        ),
      ));
      await tester.tap(find.text('Lavoro'));
      await tester.tap(find.text('Salva'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    final all = MoodRepository(box).getInRange(DateTime(2000), DateTime(2100));
    expect(all.length, 1); // aggiornata, non duplicata
    expect(all.first.logId, entry.logId);
    expect(all.first.triggers, contains(TriggerTag.work));
  });
}
