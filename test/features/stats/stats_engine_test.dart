import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/domain/models/mood_entry.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/features/stats/stats_engine.dart';

MoodEntry at(DateTime ts, MoodScore s) =>
    MoodEntry(logId: ts.toIso8601String(), timestamp: ts, moodScore: s, triggers: const []);

void main() {
  test('StatsRange.days', () {
    expect(StatsRange.week.days, 7);
    expect(StatsRange.month.days, 30);
    expect(StatsRange.year.days, 365);
  });

  test('statsRangeStart settimana = today-6 a mezzanotte', () {
    final start = statsRangeStart(StatsRange.week, DateTime(2026, 6, 20, 15));
    expect(start, DateTime(2026, 6, 14));
  });

  test('moodSeries: un punto per giorno, media o null', () {
    final entries = [
      at(DateTime(2026, 6, 18, 9), MoodScore.bad), // 1
      at(DateTime(2026, 6, 18, 20), MoodScore.neutral), // 3 -> media 2.0
      at(DateTime(2026, 6, 20, 10), MoodScore.good), // 4
    ];
    final s = moodSeries(entries, DateTime(2026, 6, 18), DateTime(2026, 6, 20));
    expect(s.length, 3);
    expect(s[0].average, 2.0); // 18
    expect(s[1].average, isNull); // 19 nessun dato
    expect(s[2].average, 4.0); // 20
  });

  test('currentMoodStreak conta i giorni consecutivi fino a today', () {
    final today = DateTime(2026, 6, 20, 12);
    final entries = [
      at(DateTime(2026, 6, 20, 9), MoodScore.good),
      at(DateTime(2026, 6, 19, 9), MoodScore.no),
      // 18 mancante -> streak si ferma a 2
      at(DateTime(2026, 6, 17, 9), MoodScore.good),
    ];
    expect(currentMoodStreak(entries, today), 2);
  });

  test('streak con grazia: oggi non registrato, conta fino a ieri', () {
    final today = DateTime(2026, 6, 21, 10); // oggi NON registrato
    final entries = [
      at(DateTime(2026, 6, 20, 9), MoodScore.good),
      at(DateTime(2026, 6, 19, 9), MoodScore.no),
      // 18 mancante
      at(DateTime(2026, 6, 17, 9), MoodScore.good),
    ];
    expect(currentMoodStreak(entries, today), 2); // 20 e 19
  });

  test('streak 0 se mancano sia oggi sia ieri', () {
    final today = DateTime(2026, 6, 21, 10);
    final entries = [at(DateTime(2026, 6, 19, 9), MoodScore.good)]; // 21 e 20 mancanti
    expect(currentMoodStreak(entries, today), 0);
  });

  test('monthlyMoodAverages: un bucket per mese con media corretta', () {
    final moods = [
      MoodEntry(logId: 'a', timestamp: DateTime(2026, 1, 10), moodScore: MoodScore.bad, triggers: const []),     // gen: 1
      MoodEntry(logId: 'b', timestamp: DateTime(2026, 1, 20), moodScore: MoodScore.neutral, triggers: const []), // gen: 3
      MoodEntry(logId: 'c', timestamp: DateTime(2026, 3, 5), moodScore: MoodScore.good, triggers: const []),     // mar: 4
    ];
    final out = monthlyMoodAverages(moods, DateTime(2026, 1, 1), DateTime(2026, 3, 31));
    expect(out.length, 3); // gen, feb, mar
    expect(out[0].average, 2.0); // (1+3)/2
    expect(out[1].average, isNull); // feb vuoto
    expect(out[2].average, 4.0); // mar
  });
}
