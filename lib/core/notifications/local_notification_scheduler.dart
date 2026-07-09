import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/models/habit.dart';
import 'notification_scheduler.dart';

/// Implementazione reale di [NotificationScheduler] basata su
/// `flutter_local_notifications` + `timezone`. Promemoria settimanali ricorrenti
/// per ogni giorno previsto dall'abitudine. Verificata su emulatore x86_64.
class LocalNotificationScheduler implements NotificationScheduler {
  LocalNotificationScheduler(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  static const String _channelId = 'habit_reminders';
  static const String _channelName = 'Promemoria abitudini';

  /// Inizializza timezone e plugin. Il permesso notifiche NON è più richiesto
  /// qui: si chiede "just-in-time" via [ensurePermission] quando l'utente
  /// attiva un promemoria (vedi `AddHabitScreen`).
  static Future<LocalNotificationScheduler> create() async {
    tzdata.initializeTimeZones();
    _setLocalTimezone();

    final plugin = FlutterLocalNotificationsPlugin();
    const init = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      // iOS: niente prompt all'init (coerente con il modello "just-in-time");
      // il permesso si chiede in [ensurePermission].
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await plugin.initialize(init);
    return LocalNotificationScheduler(plugin);
  }

  @override
  Future<bool> ensurePermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? true;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      final granted = await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? true;
    }
    return true; // piattaforma senza il gate (es. < Android 13)
  }

  static const MethodChannel _channel = MethodChannel('owb/notifications');

  @override
  Future<void> openNotificationSettings() =>
      _channel.invokeMethod('openNotificationSettings');

  /// Imposta `tz.local` su una zona con l'offset corrente del device (senza
  /// plugin nativi). Sufficiente per schedulare i promemoria all'ora locale;
  /// nota: dopo un cambio DST la zona scelta potrebbe divergere finché l'app
  /// non viene riavviata (follow-up: nome IANA esatto via plugin di sistema).
  static void _setLocalTimezone() {
    try {
      final offsetMs = DateTime.now().timeZoneOffset.inMilliseconds;
      for (final loc in tz.timeZoneDatabase.locations.values) {
        if (loc.currentTimeZone.offset == offsetMs) {
          tz.setLocalLocation(loc);
          return;
        }
      }
    } catch (_) {
      // fallback: resta UTC.
    }
  }

  int _id(String habitId, int weekday) =>
      (habitId.hashCode ^ (weekday * 0x9E3779B1)) & 0x7fffffff;

  tz.TZDateTime _nextInstance(int weekday, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var d = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    while (d.weekday != weekday || !d.isAfter(now)) {
      d = d.add(const Duration(days: 1));
    }
    return d;
  }

  @override
  Future<void> scheduleHabitReminder(Habit habit) async {
    await cancelHabitReminder(habit.habitId);
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'Promemoria per le tue abitudini',
        importance: Importance.defaultImportance,
      ),
    );
    for (final e in habitReminderSchedule(habit)) {
      await _plugin.zonedSchedule(
        _id(habit.habitId, e.weekday),
        'Promemoria',
        habit.title,
        _nextInstance(e.weekday, e.hour, e.minute),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  @override
  Future<void> cancelHabitReminder(String habitId) async {
    for (var w = 1; w <= 7; w++) {
      await _plugin.cancel(_id(habitId, w));
    }
  }
}
