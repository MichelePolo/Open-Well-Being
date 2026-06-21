# Piano 15 — Notifiche & tap-to-call reali (emulatore) — Implementation Plan

> **For agentic workers:** Task 1 in superpowers:subagent-driven-development (TDD headless). **Task 2 è emulatore-only** (verifica su AVD `pixel7a_api35` x86_64) — NON dimostrabile con `flutter test`.

**Goal:** Cablare i plugin reali dietro i seam esistenti: **promemoria abitudini** (`flutter_local_notifications`) e **tap-to-call** dell'emergenza (`url_launcher tel:`). Verificabili sull'**emulatore x86_64** (plugin di sistema standard, non arm64-only come Gemma).

**Architecture:** I seam `NotificationScheduler` (`scheduleHabitReminder`/`cancelHabitReminder`) e `PhoneDialer` (`dial`) esistono già con default no-op. Questo piano: (1) helper puri testabili headless (Task 1), (2) impl reali dei plugin + wiring + config Android, verificati sull'emulatore (Task 2). Default no-op restano per i test headless.

**Tech Stack:** Flutter, flutter_riverpod, flutter_local_notifications, url_launcher, timezone, flutter_test.

## Global Constraints

- Default no-op (`NoopNotificationScheduler`, `NoopPhoneDialer`) **restano** per la suite headless; le impl reali sono override in `main.dart`.
- Niente regressioni: suite headless verde dopo Task 1; i plugin entrano solo nel Task 2 (override in main, non importati dai test).
- TDD per Task 1; `flutter analyze` pulito. Comandi flutter: prefissare `export PATH="$PATH:$HOME/development/flutter/bin"`. Suite intera con `timeout 420`.

---

### Task 1: Helper puri (tel: URI + schedule promemoria) — HEADLESS

**Files:**
- Modify: `lib/features/chat/phone_dialer.dart` (aggiungi `telUri`)
- Modify: `lib/core/notifications/notification_scheduler.dart` (aggiungi `habitReminderSchedule`)
- Test: `test/features/chat/phone_dialer_test.dart` (nuovo o esistente)
- Test: `test/core/notifications/notification_schedule_test.dart`

**Interfaces:**
- Produces:
  - `Uri telUri(String phone)` — costruisce un URI `tel:` ripulendo spazi e separatori (mantiene `+` e cifre). Es. `telUri('06 7720 8977')` → `Uri(scheme: 'tel', path: '0677208977')`; `telUri('+39 02 1234567')` → path `+390 2...` → `+39021234567`.
  - `List<({int weekday, int hour, int minute})> habitReminderSchedule(Habit habit)` — se `!reminderEnabled` o `reminderTime` null → `[]`. Parse `reminderTime` "HH:mm". Se `frequency == daily` → un'entry per ogni weekday 1..7; se `custom` → un'entry per ciascun giorno in `daysOfWeek`. Ogni entry ha hour/minute dal reminderTime.

- [ ] **Step 1: Scrivi i test (falliscono)**

`test/features/chat/phone_dialer_test.dart` (aggiungi se esiste):
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/chat/phone_dialer.dart';

void main() {
  test('telUri ripulisce spazi/separatori e mantiene il +', () {
    expect(telUri('06 7720 8977').scheme, 'tel');
    expect(telUri('06 7720 8977').path, '0677208977');
    expect(telUri('+39 02-1234567').path, '+39021234567');
    expect(telUri('112').path, '112');
  });
}
```

`test/core/notifications/notification_schedule_test.dart`:
```dart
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
```

- [ ] **Step 2: Esegui (FALLISCONO)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/phone_dialer_test.dart test/core/notifications/notification_schedule_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

In `phone_dialer.dart` aggiungi (top-level):
```dart
Uri telUri(String phone) {
  final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
  return Uri(scheme: 'tel', path: cleaned);
}
```
In `notification_scheduler.dart` aggiungi (top-level, importa `Habit`/enums già presenti):
```dart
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
```

- [ ] **Step 4: Esegui (PASSA) + suite intera + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`; analyze pulito.
```bash
git add lib/features/chat/phone_dialer.dart lib/core/notifications/notification_scheduler.dart test/features/chat/phone_dialer_test.dart test/core/notifications/notification_schedule_test.dart
git commit -m "feat: helper puri telUri + habitReminderSchedule (per notifiche/tap-to-call reali)"
```

---

### Task 2: 🟢 EMULATORE — impl reali plugin + wiring + config Android

> ⚠️ **NON dimostrabile con `flutter test`.** Verifica sull'AVD `pixel7a_api35` (x86_64). Da eseguire col controllore (build + osservazione via app e `adb`). Tenere `flutter analyze` pulito e la suite headless ancora verde (Task 1 non dipende da questo).

**Files:**
- Modify: `pubspec.yaml` (`flutter_local_notifications`, `url_launcher`, `timezone`)
- Create: `lib/features/chat/url_launcher_phone_dialer.dart` (`UrlLauncherPhoneDialer`)
- Create: `lib/core/notifications/local_notification_scheduler.dart` (`LocalNotificationScheduler`)
- Modify: `lib/main.dart` (init plugin + permesso + override `notificationSchedulerProvider`/`phoneDialerProvider`)
- Modify: `android/app/src/main/AndroidManifest.xml` (`<queries>` per `tel:`, permessi notifiche/boot)

**Passi:**
- [ ] Aggiungi le dipendenze; `flutter pub get`.
- [ ] `UrlLauncherPhoneDialer`: `dial(phone)` → `launchUrl(telUri(phone), mode: LaunchMode.externalApplication)`.
- [ ] `LocalNotificationScheduler implements NotificationScheduler`:
  - init: `FlutterLocalNotificationsPlugin`, `AndroidInitializationSettings('@mipmap/ic_launcher')`, canale "Promemoria abitudini"; `tz.initializeTimeZones()` + local timezone.
  - `scheduleHabitReminder(habit)`: prima `cancelHabitReminder(habit.habitId)`; per ogni entry di `habitReminderSchedule(habit)` → `zonedSchedule(_id(habitId, weekday), title, body, <prossima occorrenza weekday+ora>, matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime, androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle)`. `_id` deterministico da `habitId.hashCode` + weekday (mascherato a 31 bit).
  - `cancelHabitReminder(habitId)`: cancella gli id per weekday 1..7.
  - richiesta permesso `POST_NOTIFICATIONS` (Android 13+) all'init.
- [ ] `main.dart`: inizializza il plugin + override `notificationSchedulerProvider` (`LocalNotificationScheduler`) e `phoneDialerProvider` (`UrlLauncherPhoneDialer`).
- [ ] AndroidManifest: `<queries><intent><action android:name="android.intent.action.DIAL"/><data android:scheme="tel"/></intent></queries>`; permessi `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `USE_EXACT_ALARM`/`SCHEDULE_EXACT_ALARM` solo se si usa schedule esatto (qui inesatto → non necessari). Receiver di flutter_local_notifications come da README del plugin.
- [ ] **Verifica sull'emulatore** (`flutter emulators --launch pixel7a_api35`, poi `flutter run -d emulator-XXXX`):
  - Abitudini → crea abitudine con promemoria → concedi il permesso notifiche. Verifica via `adb shell dumpsys notification` / `pendingNotificationRequests` che il promemoria sia schedulato.
  - Chat → messaggio di crisi → "Chiama" → si apre il **dialer** col numero (verifica con `adb shell dumpsys activity activities | grep -i dial` o l'app Telefono in primo piano).
- [ ] Commit: `feat: notifiche locali reali + tap-to-call (url_launcher) [emulator-verified]`.

---

## Verifica finale (Task 1, headless)

- [ ] `export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo EXIT=$?` → `EXIT=0`.
- [ ] `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura:** ✅ helper puri testabili (telUri, habitReminderSchedule) in Task 1; impl reali plugin + config Android verificate sull'emulatore in Task 2. **Note:** tap-to-call apre il dialer ma non avvia la chiamata sull'emulatore (niente SIM) — l'intent è comunque verificabile. Notifiche reali pienamente funzionanti su x86_64.

**Coerenza:** seam esistenti riusati; default no-op mantenuti per la suite headless; plugin isolati nel Task 2 (override in main). Gemma resta l'unico device-only arm64.
