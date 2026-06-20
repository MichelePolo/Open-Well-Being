import '../../domain/models/habit.dart';
import '../../domain/vocab/habit_enums.dart';

/// True se [habit] è da svolgere nel giorno [day].
bool habitAppliesOn(Habit habit, DateTime day) {
  if (habit.frequency == HabitFrequency.daily) return true;
  return habit.daysOfWeek.contains(day.weekday);
}
