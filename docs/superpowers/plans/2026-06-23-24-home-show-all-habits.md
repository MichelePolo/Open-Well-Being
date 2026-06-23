# Piano 24 — Bugfix: abitudini "giorni scelti" invisibili in Home

> Diagnosi corretta dopo un primo falso positivo (non era il form/overflow). Fix in TDD.

**Sintomo (utente):** creando un'abitudine con "Giorni scelti" (es. Lun/Mer/Gio), "Salva" torna alla Home ma l'abitudine **non compare**. Con o senza notifiche.

**Causa radice:** la `HabitChecklist` filtrava le abitudini con `habitAppliesOn(h, oggi)`: le custom comparivano **solo nei giorni selezionati**. Aggiungendo un'abitudine per giorni diversi da oggi (oggi = martedì), questa veniva salvata ma nascosta. (Il primo tentativo — form scrollabile, PR #23 — era una diagnosi errata: "Salva" era visibile e funzionava; PR #23 chiusa.)

**Decisione di prodotto (utente):** "Mostra tutte, spuntabili sempre" — la Home elenca **tutte** le abitudini, spuntabili ogni giorno; i "giorni scelti" (`daysOfWeek`) influenzano **solo i promemoria**.

**Fix:**
- `habit_checklist.dart`: rimosso il filtro `habitAppliesOn`; mostra `getAll()`.
- Rimossi `habit_rules.dart` + `habit_rules_test.dart` (ora dead code; `daysOfWeek` resta usato da `habitReminderSchedule` per i promemoria).
- Test (red→green): "mostra anche le abitudini con giorni scelti non previsti oggi".

**Verifica:** suite headless **156 verdi**, `flutter analyze` pulito.

**Nota:** il progress bar della Home ora conta su tutte le abitudini (denominatore = tutte), coerente col nuovo modello.
