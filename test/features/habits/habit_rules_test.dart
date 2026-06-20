import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/domain/models/habit.dart';
import 'package:open_well_being/domain/schema.dart';
import 'package:open_well_being/domain/vocab/habit_enums.dart';
import 'package:open_well_being/features/habits/habit_rules.dart';

Habit _habit({required HabitFrequency freq, Set<int> days = const {}}) => Habit(
      habitId: 'h',
      title: 't',
      category: HabitCategory.rest,
      frequency: freq,
      daysOfWeek: days,
      createdAt: DateTime.utc(2026, 6, 1),
      reminderEnabled: false,
      reminderTime: null,
      history: const {},
      schemaVersion: kSchemaVersion,
    );

void main() {
  test('daily si applica sempre', () {
    expect(habitAppliesOn(_habit(freq: HabitFrequency.daily), DateTime(2026, 6, 20)), true);
  });

  test('custom si applica solo nei giorni indicati', () {
    // 2026-06-20 è un sabato (weekday 6)
    final sat = DateTime(2026, 6, 20);
    expect(habitAppliesOn(_habit(freq: HabitFrequency.custom, days: {6}), sat), true);
    expect(habitAppliesOn(_habit(freq: HabitFrequency.custom, days: {1, 2}), sat), false);
  });
}
