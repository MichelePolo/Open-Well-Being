import '../../domain/models/habit.dart';
import '../../domain/vocab/habit_enums.dart';

abstract class NotificationScheduler {
  /// Richiede (o verifica) il permesso notifiche, da chiamare "just-in-time"
  /// quando l'utente attiva un promemoria. Ritorna `true` se concesso.
  Future<bool> ensurePermission();

  /// Apre le impostazioni di sistema delle notifiche dell'app (per riabilitare
  /// il permesso dopo un diniego, quando il dialog non viene più mostrato).
  Future<void> openNotificationSettings();

  Future<void> scheduleHabitReminder(Habit habit);
  Future<void> cancelHabitReminder(String habitId);
}

/// Implementazione di default che non fa nulla. L'integrazione reale con
/// flutter_local_notifications è un follow-up confinato al wiring di piattaforma.
class NoopNotificationScheduler implements NotificationScheduler {
  const NoopNotificationScheduler();

  @override
  Future<bool> ensurePermission() async => true;

  @override
  Future<void> openNotificationSettings() async {}

  @override
  Future<void> scheduleHabitReminder(Habit habit) async {}

  @override
  Future<void> cancelHabitReminder(String habitId) async {}
}

/// Genera un elenco di promemoria (weekday, hour, minute) per un'abitudine.
/// Se `reminderEnabled == false` o `reminderTime` è null, ritorna `[]`.
/// Parse `reminderTime` come "HH:mm".
/// Se `frequency == daily` → un'entry per ogni weekday 1..7;
/// se `custom` → un'entry per ciascun giorno in `daysOfWeek`.
List<({int weekday, int hour, int minute})> habitReminderSchedule(Habit habit) {
  if (!habit.reminderEnabled || habit.reminderTime == null) return const [];
  final parts = habit.reminderTime!.split(':');
  if (parts.length != 2) return const [];
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return const [];
  final days = habit.frequency == HabitFrequency.daily
      ? {1, 2, 3, 4, 5, 6, 7}
      : habit.daysOfWeek;
  return [for (final w in days) (weekday: w, hour: hour, minute: minute)];
}
