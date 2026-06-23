# Piano 28 — Esercizi mindfulness nella Libreria

**Goal:** Portare i 40 esercizi di `docs/Mindfullness.md` nella Libreria (sezione Articoli), in versione breve e amichevole, mappati sulle 4 categorie esistenti.

**Decisioni utente:** tono = versione breve/amichevole (stile articoli esistenti); struttura = dentro "Articoli" (no nuova UI), categorie attuali (Ansia/Produttività/Sonno/Consapevolezza).

**Implementazione:**
- `lib/features/learn/exercise_catalog.dart`: `mindfulnessExercises` = **36** `LearnArticle` (gli esercizi 1/8/13/14 del documento sono già i 4 articoli introduttivi → niente duplicati; 4 + 36 = 40 tecniche).
- `learn_catalog.dart`: `learnCatalog` include `...mindfulnessExercises` (spread const) → la Libreria e il filtro per categoria li mostrano senza modifiche alla UI.
- Contenuto EDUCATIVO (non clinico); fonte completa in `docs/Mindfullness.md`.

**Verifica:** test (catalogo = 40, 36 esercizi, id univoci, categorie coperte) + suite headless 177 verdi, analyze pulito.

**Follow-up possibile:** sezione/categorie dedicate agli esercizi; collegare un esercizio come "Suggerimento del giorno"; preferiti.
