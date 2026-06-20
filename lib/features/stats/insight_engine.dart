import '../../core/util/dates.dart';
import '../../domain/models/habit.dart';
import '../../domain/models/mood_entry.dart';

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

  final overall = avgOf(byDay.keys);
  final out = <String>[];

  for (final habit in habits) {
    final completedDays = habit.history.entries
        .where((e) => e.value == true && byDay.containsKey(e.key))
        .map((e) => e.key)
        .toList();
    if (completedDays.length < minSample) continue;
    final avgCompleted = avgOf(completedDays);
    if (avgCompleted > overall) {
      out.add('Nei giorni in cui completi «${habit.title}», il tuo umore medio è più alto.');
    }
  }
  return out;
}
