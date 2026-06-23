# Piano 21 — Permesso notifiche "just-in-time" — Implementation Plan

> **For agentic workers:** Task unico, **headless TDD** (superpowers:subagent-driven-development).

**Goal:** Richiedere il permesso notifiche (POST_NOTIFICATIONS, Android 13+) **nel momento in cui l'utente attiva un promemoria** (switch in `AddHabitScreen`), invece che all'avvio app. Se negato: lo switch torna OFF e un avviso (SnackBar) guida alle Impostazioni. Così la schedulazione promemoria è affidabile (causa-radice del bug "Salva non torna alla Home" = permesso non concesso al momento giusto — vedi diagnosi 2026-06-23).

**Tech Stack:** Flutter, flutter_local_notifications, Riverpod.

## Global Constraints

- `flutter analyze` pulito; suite headless verde (`timeout 420 flutter test`). Prefisso `export PATH="$PATH:$HOME/development/flutter/bin"`.
- Il seam `NotificationScheduler` resta l'unico punto di contatto con la piattaforma; il default `Noop` non deve mai bloccare i test headless.
- Best-effort a save-time invariato (try/catch già presente): il permesso può essere revocato tra toggle e salvataggio.

---

### Task 1: ensurePermission() + richiesta al toggle — HEADLESS

**Files:**
- Modify: `lib/core/notifications/notification_scheduler.dart` (interfaccia + Noop)
- Modify: `lib/core/notifications/local_notification_scheduler.dart` (impl + rimuovi richiesta all'avvio)
- Modify: `lib/features/habits/add_habit_screen.dart` (switch → richiesta JIT + SnackBar su diniego)
- Modify: `test/features/habits/add_habit_screen_test.dart` (fakes + nuovo test diniego)

**Interfaces:**
- `NotificationScheduler.ensurePermission() -> Future<bool>`: richiede/verifica il permesso, `true` se concesso.
- `NoopNotificationScheduler.ensurePermission()` → `true` (headless non bloccato).
- `LocalNotificationScheduler.ensurePermission()`: su Android chiama `requestNotificationsPermission()` e ritorna `granted ?? true`; se non-Android (resolve null) → `true`. `create()` NON richiede più il permesso all'avvio.
- `AddHabitScreen`: lo `SwitchListTile` chiama un handler async:
  - se `value == false` → `_reminder = false`.
  - se `value == true` → `granted = await ensurePermission()`; se concesso `_reminder = true`, altrimenti `_reminder = false` + `SnackBar` ("Per i promemoria serve il permesso notifiche. Abilitalo dalle Impostazioni.").

- [ ] **Step 1: Test (rosso)** — in `add_habit_screen_test.dart`:
  - aggiungi `ensurePermission()` ai fakes esistenti (`_FakeScheduler`, `_ThrowingScheduler`) → `async => true`.
  - nuovo `_DenyingScheduler` con `ensurePermission() async => false`.
  - nuovo test: attivando lo switch con `_DenyingScheduler`, dopo `pump` lo `Switch` resta OFF (`value == false`) e compare la SnackBar con il testo del permesso.
  - i test esistenti che attivano lo switch: aggiungere un `pump` extra dopo il tap dello switch (handler ora async).

- [ ] **Step 2: Esegui (FALLISCE)** — `flutter test test/features/habits/add_habit_screen_test.dart` → il nuovo test fallisce (handler ancora sincrono, nessuna SnackBar; e `ensurePermission` non esiste sull'interfaccia → errore di compilazione che guida l'implementazione).

- [ ] **Step 3: Implementa** — interfaccia + Noop + Local + AddHabitScreen come da Interfaces.

- [ ] **Step 4: Esegui (PASSA) + suite intera + analyze + commit**
  - `timeout 420 flutter test; echo EXIT=$?` → 0; `flutter analyze` pulito.
  - commit: `feat(notifiche): permesso just-in-time all'attivazione promemoria`.

---

## Verifica device (post-merge, opzionale, Pixel via cavo)

- Revoca il permesso notifiche dell'app dalle Impostazioni; in app attiva un promemoria → deve comparire il dialog di sistema; se neghi, lo switch torna OFF + avviso; se concedi, l'abitudine schedula (verifica `adb shell dumpsys alarm`).

## Self-Review

**Copertura:** richiesta JIT al toggle + diniego gestito (UX) + rimozione richiesta all'avvio. **Limiti:** dopo un diniego "definitivo" Android non rimostra il dialog (è atteso: l'avviso rimanda alle Impostazioni). Deep-link diretto alle impostazioni di sistema = follow-up minore. **Coerenza:** seam intatto, Noop non bloccante, best-effort a save-time invariato.
