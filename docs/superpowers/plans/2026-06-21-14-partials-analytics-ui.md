# Piano 14 — Chiusura parziali (analytics & UI) — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development. Tutti i task sono **testabili headless** (no device, no plugin).

**Goal:** Chiudere tre parziali di spec dentro funzionalità già costruite: (1) correlazioni **trigger↔umore** (spec §4 Tab 4), (2) grafico **"Anno"** aggregato nello storico umore, (3) **UI frequenza custom** delle abitudini (il modello la supporta già).

**Architecture:** Solo logica pura + UI esistenti. Trigger insights estendono `insight_engine`; l'aggregazione annuale estende `stats_engine`; la frequenza custom estende `AddHabitScreen` (modello `Habit.frequency`/`daysOfWeek` e `habitAppliesOn` già pronti).

**Tech Stack:** Flutter, flutter_riverpod, flutter_test.

## Global Constraints

- **Onestà del dato** (spec §6, U2/U3): insight solo oltre `minSample` giorni; niente correlazioni su campioni minimi.
- Niente modifiche al data layer se non strettamente necessarie; pattern test consolidati (scritture Hive in `testWidgets` solo dentro `tester.runAsync`).
- TDD; `flutter analyze` pulito. Comandi flutter: prefissare `export PATH="$PATH:$HOME/development/flutter/bin"`. Suite intera con `timeout 420`.

---

### Task 1: Correlazioni trigger↔umore

**Files:**
- Modify: `lib/domain/vocab/trigger_tag.dart` (aggiungi `triggerTagLabels` se non esiste già altrove)
- Modify: `lib/features/stats/insight_engine.dart` (nuova funzione `triggerMoodInsights`)
- Modify: `lib/features/stats/stats_page.dart` (mostra anche i trigger insights)
- Test: `test/features/stats/insight_engine_test.dart`

**Interfaces:**
- Produces:
  - `const Map<TriggerTag, String> triggerTagLabels` (Lavoro, Famiglia, Relazioni, Sonno, Salute, Finanze, Esercizio, Sociale). *(Se una mappa label dei trigger esiste già — es. usata in `AddDetailsScreen` — riusala invece di duplicarla.)*
  - `List<String> triggerMoodInsights({required List<MoodEntry> moods, int minSample = kMinInsightSample})` — per ogni `TriggerTag`: un giorno "ha" il trigger se almeno una entry di quel giorno lo include; calcola media umore dei giorni-con-trigger vs giorni-senza; se i giorni-con ≥ `minSample`, i giorni-senza non sono vuoti e `avgWith < avgWithout`, emette: `'Quando tra i fattori c'è «<label>», il tuo umore medio tende a essere più basso.'`

- [ ] **Step 1: Scrivi il test (fallisce)**

In `test/features/stats/insight_engine_test.dart` aggiungi:
```dart
  test('triggerMoodInsights: trigger associato a umore basso, oltre soglia', () {
    final base = DateTime(2026, 6, 1, 9);
    final moods = <MoodEntry>[];
    // 6 giorni con "sleep" + umore basso (2)
    for (var i = 0; i < 6; i++) {
      moods.add(MoodEntry(
        logId: 's$i', timestamp: base.add(Duration(days: i)),
        moodScore: MoodScore.no, triggers: const [TriggerTag.sleep],
      ));
    }
    // 6 giorni senza "sleep" + umore alto (4)
    for (var i = 6; i < 12; i++) {
      moods.add(MoodEntry(
        logId: 'g$i', timestamp: base.add(Duration(days: i)),
        moodScore: MoodScore.good, triggers: const [TriggerTag.work],
      ));
    }
    final out = triggerMoodInsights(moods: moods, minSample: 5);
    expect(out.any((s) => s.contains('Sonno')), true);
  });

  test('triggerMoodInsights: sotto soglia → nessun insight', () {
    final base = DateTime(2026, 6, 1, 9);
    final moods = [
      for (var i = 0; i < 3; i++)
        MoodEntry(logId: 'x$i', timestamp: base.add(Duration(days: i)),
            moodScore: MoodScore.no, triggers: const [TriggerTag.sleep]),
      MoodEntry(logId: 'h', timestamp: base.add(const Duration(days: 9)),
          moodScore: MoodScore.good, triggers: const []),
    ];
    expect(triggerMoodInsights(moods: moods, minSample: 5), isEmpty);
  });
```
> NB: la label attesa ("Sonno") dipende da `triggerTagLabels[TriggerTag.sleep]`.

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/stats/insight_engine_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

In `trigger_tag.dart` aggiungi `triggerTagLabels` (se non già presente altrove).
In `insight_engine.dart` aggiungi `triggerMoodInsights` (raggruppa per giorno; per ogni trigger confronta media con/senza; soglia `minSample`).
In `stats_page.dart` combina gli insight: `final insights = [...generateInsights(moods: moods, habits: habits), ...triggerMoodInsights(moods: moods)];` (mantieni invariata la sezione "I tuoi insight").

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/stats/insight_engine_test.dart && flutter analyze
```
Expected: PASS, analyze pulito.
```bash
git add lib/domain/vocab/trigger_tag.dart lib/features/stats/insight_engine.dart lib/features/stats/stats_page.dart test/features/stats/insight_engine_test.dart
git commit -m "feat(stats): correlazioni trigger-umore (insight onesti oltre soglia)"
```

---

### Task 2: Grafico "Anno" aggregato per mese

**Files:**
- Modify: `lib/features/stats/stats_engine.dart` (nuova `monthlyMoodAverages`)
- Modify: `lib/features/stats/stats_page.dart` (per `StatsRange.year` usa l'aggregazione mensile)
- Test: `test/features/stats/stats_engine_test.dart`

**Interfaces:**
- Produces: `List<({DateTime day, double? average})> monthlyMoodAverages(List<MoodEntry> entries, DateTime start, DateTime end)` — un punto per mese di calendario nell'intervallo `[start, end]` (`day` = primo del mese), `average` = media dei punteggi del mese o `null` se vuoto. Stessa forma di record di `moodSeries` così la UI riusa lo stesso ciclo di rendering.

- [ ] **Step 1: Scrivi il test (fallisce)**

In `test/features/stats/stats_engine_test.dart` aggiungi:
```dart
  test('monthlyMoodAverages: un bucket per mese con media corretta', () {
    final moods = [
      MoodEntry(logId: 'a', timestamp: DateTime(2026, 1, 10), moodScore: MoodScore.bad, triggers: const []),     // gen: 1
      MoodEntry(logId: 'b', timestamp: DateTime(2026, 1, 20), moodScore: MoodScore.neutral, triggers: const []), // gen: 3
      MoodEntry(logId: 'c', timestamp: DateTime(2026, 3, 5), moodScore: MoodScore.good, triggers: const []),     // mar: 4
    ];
    final out = monthlyMoodAverages(moods, DateTime(2026, 1, 1), DateTime(2026, 3, 31));
    expect(out.length, 3); // gen, feb, mar
    expect(out[0].average, 2.0); // (1+3)/2
    expect(out[1].average, isNull); // feb vuoto
    expect(out[2].average, 4.0); // mar
  });
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/stats/stats_engine_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`monthlyMoodAverages` in `stats_engine.dart`: itera i mesi di calendario da `start` a `end`; per ogni mese media dei `moodScore.value` delle entry in quel mese (o `null`). In `stats_page.dart`:
```dart
final series = _range == StatsRange.year
    ? monthlyMoodAverages(moods, start, today)
    : moodSeries(moods, start, today);
```
(il ciclo di rendering delle barre resta invariato: usa `p.average`).

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`, tutti verdi; analyze pulito.
```bash
git add lib/features/stats/stats_engine.dart lib/features/stats/stats_page.dart test/features/stats/stats_engine_test.dart
git commit -m "feat(stats): vista Anno aggregata per mese (no 365 barre)"
```

---

### Task 3: UI frequenza custom abitudini

**Files:**
- Modify: `lib/features/habits/add_habit_screen.dart`
- Test: `test/features/habits/add_habit_screen_test.dart`

**Interfaces:**
- In `AddHabitScreen`: selettore frequenza **"Tutti i giorni"** (daily) / **"Giorni scelti"** (custom). Se "Giorni scelti", mostra chip per i giorni (Lun=1 … Dom=7); il salvataggio imposta `frequency` e `daysOfWeek` coerenti. Salva disabilitato se "Giorni scelti" senza alcun giorno selezionato.

- [ ] **Step 1: Aggiungi il test (fallisce)**

In `test/features/habits/add_habit_screen_test.dart` aggiungi un test (pattern del file: box Hive temporaneo + `tester.runAsync`): inserisci titolo, seleziona "Giorni scelti", tocca "Lun" e "Mer", premi "Salva"; verifica (da nuova istanza repo) che l'abitudine salvata abbia `frequency == HabitFrequency.custom` e `daysOfWeek == {1, 3}`.

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/habits/add_habit_screen_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

In `add_habit_screen.dart`: stato `bool _custom = false; final Set<int> _days = {};`. Aggiungi un selettore (es. due `ChoiceChip` o `SegmentedButton`) per daily/custom; se `_custom`, una `Wrap` di `FilterChip` per Lun..Dom (mappa 1..7). In `_save`: `frequency: _custom ? HabitFrequency.custom : HabitFrequency.daily`, `daysOfWeek: _custom ? Set.of(_days) : const {}`. Disabilita "Salva" se titolo vuoto **oppure** (`_custom` e `_days` vuoto).

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`, tutti verdi; analyze pulito.
```bash
git add lib/features/habits/add_habit_screen.dart test/features/habits/add_habit_screen_test.dart
git commit -m "feat(habits): UI frequenza custom (giorni della settimana)"
```

---

## Verifica finale del piano

- [ ] `export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo EXIT=$?` → `EXIT=0`.
- [ ] `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura parziali (testabili headless):** ✅ trigger↔umore (Task 1), grafico Anno aggregato (Task 2), UI frequenza custom abitudini (Task 3). **NON in questo piano (device-only):** audio reale, notifiche reali, BYO-key cloud — sessioni separate sul device. **Fuori scope/decisione prodotto:** account + sync cloud (vedi `docs/backlog.md`).

**Coerenza:** insight con soglia `minSample` (onestà del dato); `monthlyMoodAverages` stessa forma di record di `moodSeries` (UI invariata); modello/`habitAppliesOn` per la frequenza custom già esistenti. Pattern test Hive in `tester.runAsync`.
