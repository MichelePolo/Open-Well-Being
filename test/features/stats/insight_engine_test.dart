import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/domain/models/habit.dart';
import 'package:open_well_being/domain/models/mood_entry.dart';
import 'package:open_well_being/domain/schema.dart';
import 'package:open_well_being/domain/vocab/habit_enums.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/domain/vocab/trigger_tag.dart';
import 'package:open_well_being/features/stats/insight_engine.dart';
import 'package:open_well_being/l10n/app_localizations_it.dart';

MoodEntry mood(DateTime d, MoodScore s) =>
    MoodEntry(logId: d.toIso8601String(), timestamp: d, moodScore: s, triggers: const []);

Habit habitWithDays(String title, Map<String, bool> history) => Habit(
      habitId: title,
      title: title,
      category: HabitCategory.mentalHealth,
      frequency: HabitFrequency.daily,
      daysOfWeek: const {},
      createdAt: DateTime.utc(2026, 1, 1),
      reminderEnabled: false,
      reminderTime: null,
      history: history,
      schemaVersion: kSchemaVersion,
    );

void main() {
  test('insight prodotto quando campione >= soglia e umore più alto', () {
    final moods = <MoodEntry>[];
    final history = <String, bool>{};
    // 5 giorni con meditazione completata e umore alto (5)
    for (var i = 1; i <= 5; i++) {
      final d = DateTime(2026, 6, i);
      moods.add(mood(d, MoodScore.amazing));
      history['2026-06-${i.toString().padLeft(2, '0')}'] = true;
    }
    // 3 giorni senza meditazione e umore basso (1)
    for (var i = 6; i <= 8; i++) {
      moods.add(mood(DateTime(2026, 6, i), MoodScore.bad));
    }
    final insights = generateInsights(
      l10n: AppLocalizationsIt(),
      moods: moods,
      habits: [habitWithDays('Meditazione', history)],
    );
    expect(insights.any((s) => s.contains('Meditazione')), true);
  });

  test('nessun insight quando completati hanno umore <= non-completati (baseline onesto)', () {
    final moods = <MoodEntry>[];
    final history = <String, bool>{};
    // 5 giorni con abitudine completata, umore neutro (3)
    for (var i = 1; i <= 5; i++) {
      final d = DateTime(2026, 6, i);
      moods.add(mood(d, MoodScore.neutral));
      history['2026-06-${i.toString().padLeft(2, '0')}'] = true;
    }
    // 5 giorni senza abitudine, umore alto (5)
    for (var i = 6; i <= 10; i++) {
      moods.add(mood(DateTime(2026, 6, i), MoodScore.amazing));
    }
    final insights = generateInsights(
      l10n: AppLocalizationsIt(),
      moods: moods,
      habits: [habitWithDays('Corsa', history)],
    );
    // avgCompleted=3, avgNotCompleted=5 → 3 > 5 è falso → nessun insight
    expect(insights, isEmpty);
  });

  test('nessun insight sotto la soglia minima di campioni', () {
    final moods = <MoodEntry>[];
    final history = <String, bool>{};
    for (var i = 1; i <= 3; i++) {
      final d = DateTime(2026, 6, i);
      moods.add(mood(d, MoodScore.amazing));
      history['2026-06-0$i'] = true;
    }
    final insights = generateInsights(
      l10n: AppLocalizationsIt(),
      moods: moods,
      habits: [habitWithDays('Meditazione', history)],
    );
    expect(insights, isEmpty);
  });

  test('triggerMoodInsights: trigger associato a umore basso, oltre soglia', () {
    final base = DateTime(2026, 6, 1, 9);
    final moods = <MoodEntry>[];
    // 6 giorni con "sleep" + umore basso (2)
    for (var i = 0; i < 6; i++) {
      moods.add(MoodEntry(
        logId: 's$i', timestamp: base.add(Duration(days: i)),
        moodScore: MoodScore.no, triggers: const [TriggerTag.lackOfSleep],
      ));
    }
    // 6 giorni senza "sleep" + umore alto (4)
    for (var i = 6; i < 12; i++) {
      moods.add(MoodEntry(
        logId: 'g$i', timestamp: base.add(Duration(days: i)),
        moodScore: MoodScore.good, triggers: const [TriggerTag.work],
      ));
    }
    final out = triggerMoodInsights(moods: moods, minSample: 5, l10n: AppLocalizationsIt());
    expect(out.any((s) => s.contains('Sonno')), true);
  });

  test('triggerMoodInsights: sotto soglia → nessun insight', () {
    final base = DateTime(2026, 6, 1, 9);
    final moods = [
      for (var i = 0; i < 3; i++)
        MoodEntry(logId: 'x$i', timestamp: base.add(Duration(days: i)),
            moodScore: MoodScore.no, triggers: const [TriggerTag.lackOfSleep]),
      MoodEntry(logId: 'h', timestamp: base.add(const Duration(days: 9)),
          moodScore: MoodScore.good, triggers: const []),
    ];
    expect(triggerMoodInsights(moods: moods, minSample: 5, l10n: AppLocalizationsIt()), isEmpty);
  });
}
