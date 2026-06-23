# Piano 23 — Bugfix: aggiunta abitudine "giorni scelti" non salvabile (overflow)

> Trovato via systematic-debugging. Fix in TDD (red→green).

**Sintomo (utente):** "L'aggiunta delle abitudini con o senza notifica non funziona se seleziono i giorni specifici."

**Causa radice (confermata):** `AddHabitScreen` usa un `Column` **non scrollabile** dentro `Scaffold(body: SafeArea(...))`. Selezionando "Giorni scelti" il form cresce (chip dei 7 giorni); con la **tastiera aperta** (mentre si scrive il titolo) lo `Scaffold` (`resizeToAvoidBottomInset`) rimpicciolisce il body e il contenuto supera l'altezza disponibile → **RenderFlex overflow**, con il bottone **"Salva" spinto fuori dall'area visibile/toccabile**. Quindi "l'aggiunta non funziona" = Salva irraggiungibile. Indipendente dalle notifiche (coerente con "con o senza notifica").

**Riproduzione headless:** viewport 400×600 + `viewInsets.bottom: 260` (tastiera) + "Giorni scelti" + un giorno → prima del fix `tester.takeException()` = `A RenderFlex overflowed by 100 pixels on the bottom`.

**Fix:** avvolgere il form in `SingleChildScrollView` (sposta lì il padding). Il form scrolla e "Salva" resta sempre raggiungibile.

**Verifica:** test di riproduzione (red→green) + suite headless **158 verdi** + `flutter analyze` pulito.

**File:**
- `lib/features/habits/add_habit_screen.dart` (Padding+Column → SingleChildScrollView+Column)
- `test/features/habits/add_habit_screen_test.dart` (test "giorni scelti con tastiera aperta…")

**Nota correlata (non è questo bug):** un'abitudine "giorni scelti" compare nella Home solo nei giorni selezionati (`habitAppliesOn`) — è di design; se in futuro confonde, valutare un indicatore/"mostra tutte".
