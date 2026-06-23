# Piano 26 — Micro-debiti abitudini/promemoria — Implementation Plan

> Tre piccoli miglioramenti coesi (AddHabitScreen + NotificationScheduler), headless TDD dove possibile.

**Goal:**
1. **Form aggiunta abitudine scrollabile** (evita overflow con tastiera/giorni scelti).
2. **Time-picker promemoria**: scegliere l'orario invece dell'hardcoded 09:00.
3. **Deep-link impostazioni notifiche**: se il permesso è negato, azione "Impostazioni" che apre le impostazioni notifiche dell'app.

**Tech Stack:** Flutter, flutter_local_notifications, `app_settings` (deep-link), Riverpod.

## Global Constraints
- `flutter analyze` pulito; suite headless verde (`timeout 420 flutter test`). Prefisso `export PATH="$PATH:$HOME/development/flutter/bin"`.
- Seam `NotificationScheduler` unico punto di contatto piattaforma; `Noop` non blocca i test.

---

### Task 1: form scrollabile — HEADLESS (TDD)
- Test: viewport basso + `viewInsets` (tastiera) + "Giorni scelti" → niente RenderFlex overflow, "Salva" raggiungibile.
- Impl: `AddHabitScreen` `Padding`→`SingleChildScrollView`.

### Task 2: time-picker promemoria — HEADLESS (TDD)
- Stato `TimeOfDay _reminderTime = (9,0)`. Quando `_reminder` è ON, mostra una riga "Promemoria alle HH:mm" che apre `showTimePicker`.
- `_save` usa l'orario scelto (format "HH:mm" zero-padded) invece di "09:00".
- Test: con promemoria ON compare la riga con "09:00"; tap → si apre il picker (find 'OK'); salvataggio persiste l'orario mostrato.

### Task 3: deep-link impostazioni notifiche — HEADLESS (TDD) + device
- `pubspec`: `app_settings`.
- `NotificationScheduler.openNotificationSettings()` (Noop: no-op; Local: `AppSettings.openAppSettings(type: notification)`).
- `_onReminderChanged` su diniego: `SnackBar` con `SnackBarAction('Impostazioni')` → `openNotificationSettings()`.
- Test: con `_DenyingScheduler`, dopo il diniego compare l'azione "Impostazioni"; tap → chiama `openNotificationSettings` (fake registra la chiamata).

---

## Verifica
- Headless: `timeout 420 flutter test` verde; `flutter analyze` pulito.
- Device (Pixel): revoca permesso → attiva promemoria → "Impostazioni" apre le impostazioni notifiche; scegli un orario diverso e verifica la notifica.

## Self-Review
Tre debiti chiusi, tutti dietro UI/seam esistenti; nessun cambiamento al data layer. `app_settings` è l'unica nuova dipendenza (solo per il deep-link).
