import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/core/notifications/notification_scheduler.dart';
import 'package:open_well_being/domain/models/habit.dart';
import 'package:open_well_being/domain/schema.dart';
import 'package:open_well_being/domain/vocab/habit_enums.dart';

Habit _habit({
  required HabitFrequency frequency,
  Set<int> days = const {},
  bool reminder = true,
  String? time = '09:30',
}) =>
    Habit(
      habitId: 'h1', title: 't', category: HabitCategory.body,
      frequency: frequency, daysOfWeek: days, createdAt: DateTime(2026, 1, 1),
      reminderEnabled: reminder, reminderTime: time, history: const {},
      schemaVersion: kSchemaVersion,
    );

void main() {
  test('NoopNotificationScheduler non lancia su schedule/cancel', () async {
    final s = const NoopNotificationScheduler();
    final h = Habit(
      habitId: 'h1',
      title: 'Bere acqua',
      category: HabitCategory.body,
      frequency: HabitFrequency.daily,
      daysOfWeek: const {},
      createdAt: DateTime.utc(2026, 6, 1),
      reminderEnabled: true,
      reminderTime: '09:00',
      history: const {},
      schemaVersion: kSchemaVersion,
    );
    await s.scheduleHabitReminder(h);
    await s.cancelHabitReminder('h1');
  });

  test('daily → 7 entries con hour/minute dal reminderTime', () {
    final s = habitReminderSchedule(_habit(frequency: HabitFrequency.daily));
    expect(s.length, 7);
    expect(s.every((e) => e.hour == 9 && e.minute == 30), true);
    expect(s.map((e) => e.weekday).toSet(), {1, 2, 3, 4, 5, 6, 7});
  });

  test('custom → una entry per giorno scelto', () {
    final s = habitReminderSchedule(
        _habit(frequency: HabitFrequency.custom, days: {1, 3, 5}));
    expect(s.map((e) => e.weekday).toSet(), {1, 3, 5});
  });

  test('promemoria disattivato o orario nullo → vuoto', () {
    expect(habitReminderSchedule(_habit(frequency: HabitFrequency.daily, reminder: false)), isEmpty);
    expect(habitReminderSchedule(_habit(frequency: HabitFrequency.daily, time: null)), isEmpty);
  });
}
