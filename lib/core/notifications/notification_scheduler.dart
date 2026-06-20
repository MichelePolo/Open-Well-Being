import '../../domain/models/habit.dart';

abstract class NotificationScheduler {
  Future<void> scheduleHabitReminder(Habit habit);
  Future<void> cancelHabitReminder(String habitId);
}

/// Implementazione di default che non fa nulla. L'integrazione reale con
/// flutter_local_notifications è un follow-up confinato al wiring di piattaforma.
class NoopNotificationScheduler implements NotificationScheduler {
  const NoopNotificationScheduler();

  @override
  Future<void> scheduleHabitReminder(Habit habit) async {}

  @override
  Future<void> cancelHabitReminder(String habitId) async {}
}
