import '../../core/util/dates.dart';
import '../../domain/models/habit.dart';
import '../../domain/models/mood_entry.dart';
import '../../domain/vocab/trigger_tag.dart';

const int kMinInsightSample = 5;

List<String> generateInsights({
  required List<MoodEntry> moods,
  required List<Habit> habits,
  int minSample = kMinInsightSample,
}) {
  if (moods.isEmpty) return const [];

  // Media mood per giorno.
  final byDay = <String, List<int>>{};
  for (final m in moods) {
    byDay.putIfAbsent(dateKey(m.timestamp), () => []).add(m.moodScore.value);
  }
  double avgOf(Iterable<String> dayKeys) {
    final vals = <int>[];
    for (final k in dayKeys) {
      final dayScores = byDay[k];
      if (dayScores != null) vals.addAll(dayScores);
    }
    if (vals.isEmpty) return 0;
    return vals.reduce((a, b) => a + b) / vals.length;
  }

  final out = <String>[];

  for (final habit in habits) {
    final completedDays = habit.history.entries
        .where((e) => e.value == true && byDay.containsKey(e.key))
        .map((e) => e.key)
        .toSet();
    if (completedDays.length < minSample) continue;
    final notCompletedDays = byDay.keys.where((k) => !completedDays.contains(k)).toList();
    if (notCompletedDays.isEmpty) continue;
    final avgCompleted = avgOf(completedDays);
    final avgNotCompleted = avgOf(notCompletedDays);
    if (avgCompleted > avgNotCompleted) {
      out.add('Nei giorni in cui completi «${habit.title}», il tuo umore medio è più alto.');
    }
  }
  return out;
}

List<String> triggerMoodInsights({
  required List<MoodEntry> moods,
  int minSample = kMinInsightSample,
}) {
  if (moods.isEmpty) return const [];

  // Per ogni giorno, raccoglie il set di trigger e la lista di score.
  final dayTriggers = <String, Set<TriggerTag>>{};
  final dayScores = <String, List<int>>{};
  for (final m in moods) {
    final key = dateKey(m.timestamp);
    dayTriggers.putIfAbsent(key, () => {}).addAll(m.triggers);
    dayScores.putIfAbsent(key, () => []).add(m.moodScore.value);
  }

  double avgForDays(Iterable<String> keys) {
    final vals = <int>[];
    for (final k in keys) {
      final scores = dayScores[k];
      if (scores != null) vals.addAll(scores);
    }
    if (vals.isEmpty) return 0;
    return vals.reduce((a, b) => a + b) / vals.length;
  }

  final allDays = dayScores.keys.toSet();
  final out = <String>[];

  for (final tag in TriggerTag.values) {
    final label = triggerTagLabels[tag];
    if (label == null) continue;

    final withTrigger = allDays.where((k) => dayTriggers[k]?.contains(tag) ?? false).toSet();
    if (withTrigger.length < minSample) continue;

    final withoutTrigger = allDays.difference(withTrigger);
    if (withoutTrigger.isEmpty) continue;

    final avgWith = avgForDays(withTrigger);
    final avgWithout = avgForDays(withoutTrigger);

    if (avgWith < avgWithout) {
      out.add("Quando tra i fattori c'è «$label», il tuo umore medio tende a essere più basso.");
    }
  }
  return out;
}
