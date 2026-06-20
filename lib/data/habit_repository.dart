import 'dart:convert';

import 'package:hive/hive.dart';

import '../core/util/dates.dart';
import '../domain/models/habit.dart';

class HabitRepository {
  HabitRepository(this._box);
  final Box<String> _box;

  Future<void> upsert(Habit habit) =>
      _box.put(habit.habitId, jsonEncode(habit.toJson()));

  List<Habit> getAll() => _box.values
      .map((raw) => Habit.fromJson(jsonDecode(raw) as Map<String, dynamic>))
      .toList();

  Habit? getById(String id) {
    final raw = _box.get(id);
    if (raw == null) return null;
    return Habit.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> setCompletion(String habitId, DateTime day, bool done) async {
    final habit = getById(habitId);
    if (habit == null) {
      throw StateError('Abitudine non trovata: $habitId');
    }
    final updated = habit.copyWith(
      history: {...habit.history, dateKey(day): done},
    );
    await upsert(updated);
  }

  int currentStreak(Habit habit, {DateTime? today}) {
    var day = today ?? DateTime.now();
    var streak = 0;
    while (habit.history[dateKey(day)] == true) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Future<void> clear() => _box.clear();
}
