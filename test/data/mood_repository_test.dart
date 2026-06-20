import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/domain/models/mood_entry.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/domain/vocab/trigger_tag.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late MoodRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_mood');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('mood_logs');
    repo = MoodRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  MoodEntry entryAt(DateTime ts, MoodScore score) => MoodEntry(
        logId: ts.toIso8601String(),
        timestamp: ts,
        moodScore: score,
        triggers: const [TriggerTag.work],
      );

  test('add + getById round-trip', () async {
    final e = entryAt(DateTime.utc(2026, 6, 20, 11), MoodScore.no);
    await repo.add(e);
    final back = repo.getById(e.logId);
    expect(back, isNotNull);
    expect(back!.moodScore, MoodScore.no);
    expect(back.triggers, [TriggerTag.work]);
  });

  test('getById restituisce null per id assente', () {
    expect(repo.getById('mancante'), isNull);
  });

  test('getInRange filtra inclusivo e ordina per timestamp', () async {
    await repo.add(entryAt(DateTime.utc(2026, 6, 18), MoodScore.bad));
    await repo.add(entryAt(DateTime.utc(2026, 6, 20), MoodScore.good));
    await repo.add(entryAt(DateTime.utc(2026, 6, 25), MoodScore.amazing));

    final res = repo.getInRange(DateTime.utc(2026, 6, 18), DateTime.utc(2026, 6, 20));
    expect(res.map((e) => e.timestamp), [
      DateTime.utc(2026, 6, 18),
      DateTime.utc(2026, 6, 20),
    ]);
  });
}
