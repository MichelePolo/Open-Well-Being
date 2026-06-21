import '../../core/util/dates.dart';
import '../../domain/models/mood_entry.dart';

enum StatsRange {
  week(7),
  month(30),
  year(365);

  const StatsRange(this.days);
  final int days;
}

DateTime statsRangeStart(StatsRange range, DateTime today) {
  final midnight = DateTime(today.year, today.month, today.day);
  return midnight.subtract(Duration(days: range.days - 1));
}

List<({DateTime day, double? average})> moodSeries(
  List<MoodEntry> entries,
  DateTime start,
  DateTime end,
) {
  final startDay = DateTime(start.year, start.month, start.day);
  final endDay = DateTime(end.year, end.month, end.day);

  // Raggruppa i punteggi per chiave-giorno.
  final byDay = <String, List<int>>{};
  for (final e in entries) {
    byDay.putIfAbsent(dateKey(e.timestamp), () => []).add(e.moodScore.value);
  }

  final out = <({DateTime day, double? average})>[];
  for (var d = startDay;
      !d.isAfter(endDay);
      d = d.add(const Duration(days: 1))) {
    final scores = byDay[dateKey(d)];
    final avg = (scores == null || scores.isEmpty)
        ? null
        : scores.reduce((a, b) => a + b) / scores.length;
    out.add((day: d, average: avg));
  }
  return out;
}

List<({DateTime day, double? average})> monthlyMoodAverages(
  List<MoodEntry> entries,
  DateTime start,
  DateTime end,
) {
  final startMonth = DateTime(start.year, start.month, 1);
  final endMonth = DateTime(end.year, end.month, 1);

  // Raggruppa i punteggi per chiave-mese (es. "2026-01").
  final byMonth = <String, List<int>>{};
  for (final e in entries) {
    final key = '${e.timestamp.year}-${e.timestamp.month.toString().padLeft(2, '0')}';
    byMonth.putIfAbsent(key, () => []).add(e.moodScore.value);
  }

  final out = <({DateTime day, double? average})>[];
  var current = startMonth;
  while (!current.isAfter(endMonth)) {
    final key = '${current.year}-${current.month.toString().padLeft(2, '0')}';
    final scores = byMonth[key];
    final avg = (scores == null || scores.isEmpty)
        ? null
        : scores.reduce((a, b) => a + b) / scores.length;
    out.add((day: current, average: avg));
    // Avanza al primo del mese successivo.
    current = DateTime(current.year, current.month + 1, 1);
  }
  return out;
}

int currentMoodStreak(List<MoodEntry> entries, DateTime today) {
  final days = entries.map((e) => dateKey(e.timestamp)).toSet();
  var cursor = DateTime(today.year, today.month, today.day);
  // Grazia: se oggi non è registrato, parti da ieri.
  if (!days.contains(dateKey(cursor))) {
    cursor = cursor.subtract(const Duration(days: 1));
    if (!days.contains(dateKey(cursor))) return 0; // saltati sia oggi sia ieri
  }
  var streak = 0;
  while (days.contains(dateKey(cursor))) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}
