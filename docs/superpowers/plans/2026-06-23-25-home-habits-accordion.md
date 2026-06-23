# Piano 25 — Home abitudini: accordion "Da fare" / "Completate" (ingrigite)

> UX follow-up del Piano 24 (Home mostra tutte le abitudini → troppo rumore). Stesso branch/PR #24. TDD.

**Richiesta utente:** ridurre il rumore in Home. Le abitudini **completate oggi** vanno **ingrigite** (barrate) e separate da quelle **da fare**, raggruppate in **accordion** (sezioni espandibili).

**Decisioni utente:** criterio = **completate vs da fare (oggi)**; presentazione = **accordion**.

**Implementazione (`habit_checklist.dart`):**
- Split per stato di oggi: `todo` (`history[oggi] != true`) e `done` (`== true`).
- Due `ExpansionTile`: "Da fare · N" (espansa) e "Completate · N" (raccolta).
- Riga completata: titolo `theme.disabledColor` + `TextDecoration.lineThrough`.
- Sezioni mostrate solo se non vuote; `dividerColor: transparent` per pulizia.
- Progress bar invariata (done/tutte).

**Verifica (TDD red→green):** test "completate in sezione separata e ingrigita; da fare in evidenza" (verifica le 2 sezioni, collasso/espansione, barratura). Suite headless **157 verdi**, `flutter analyze` pulito.
