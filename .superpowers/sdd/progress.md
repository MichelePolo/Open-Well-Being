# Progress ledger — Piano 15 (Notifiche & tap-to-call reali)
Branch: worktree-plan-15-notif-tel
## Tasks (1 headless; 2 emulatore-only)
Task 1 (helper puri telUri + habitReminderSchedule): complete (575ab4f..617f81a). 152 verde.
Task 1 (helper puri): complete (575ab4f..617f81a, review clean). 152 verde.
Task 2 (impl reali plugin, EMULATORE): complete (617f81a..737ab6c). Verificato su emulator-5554 x86_64: 7 RTC_WAKEUP schedulati (promemoria abitudine), tel: apre il dialer. Fix: desugaring, abiFilters +x86_64, rimosso flutter_timezone (mismatch JVM) -> fuso locale via offset dal timezone DB. Headless 152 verde.
--- TASK 1 (headless) + TASK 2 (emulatore) COMPLETI ---

## Review finale Opus: "Pronto per il merge". Minor/debiti:
- cancelHabitReminder senza call-site UI (manca flusso edit/delete abitudine).
- orario promemoria hardcoded '09:00' (manca time picker).
- _setLocalTimezone fallback UTC silenzioso (limite DST documentato).
- POST_NOTIFICATIONS richiesto una volta sola (niente re-prompt se negato).
