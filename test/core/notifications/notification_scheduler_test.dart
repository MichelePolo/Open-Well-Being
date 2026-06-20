import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/core/notifications/notification_scheduler.dart';
import 'package:open_well_being/domain/models/habit.dart';
import 'package:open_well_being/domain/schema.dart';
import 'package:open_well_being/domain/vocab/habit_enums.dart';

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
}
