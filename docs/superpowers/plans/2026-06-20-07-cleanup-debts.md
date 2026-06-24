# Piano 07 — Chiusura debiti & consolidamento — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Chiudere i debiti accumulati nei Piani 03-05: streak con "grazia" fino a ieri, validazione titolo abitudine, refresh reattivo dopo le modifiche, e cablaggio di `AddDetailsScreen` (con aggiornamento dell'entry via `logId`, niente doppia scrittura).

**Architecture:** Reattività locale leggera tramite un `refreshTickProvider` (StateProvider<int>): i widget di lettura lo osservano, le mutazioni lo incrementano → ricostruzione e ri-lettura dai repository (che restano semplici, non-stream). `AddDetailsScreen` aggiorna l'entry esistente del check-in (stesso `logId`) invece di crearne una nuova.

**Tech Stack:** Flutter, flutter_riverpod, Hive, flutter_test.

## Global Constraints

- **Streak con grazia (decisione committente)**: lo streak conta i giorni consecutivi che terminano a **oggi** (se registrato) **oppure a ieri** (se oggi non ancora registrato); si rompe solo se si saltano sia oggi sia ieri.
- **AddDetails aggiorna, non duplica**: salvando i dettagli si **aggiorna** l'entry del check-in (stesso `logId`), mai creando un secondo `MoodEntry`.
- **Reattività**: dopo ogni mutazione (add mood, add habit, toggle, salva dettagli) le viste di lettura (Home, checklist, statistiche) si aggiornano senza dover rinavigare.
- **NON piegare il data layer per i test**; widget test che scrivono su Hive dentro `tester.runAsync`; verifica persistenza da nuova istanza.
- `MoodEntry.copyWith` è un'aggiunta di dominio LEGITTIMA (serve per l'update via logId), non un hack di test.
- TDD; `flutter analyze` pulito. Comandi flutter: prefissare `export PATH="$PATH:$HOME/development/flutter/bin"`. La suite intera può essere lenta: usare `timeout 420`.

---

### Task 1: Streak con grazia fino a ieri

**Files:**
- Modify: `lib/features/stats/stats_engine.dart` (`currentMoodStreak`)
- Test: `test/features/stats/stats_engine_test.dart` (aggiorna/estendi)

**Interfaces:**
- Produces: `currentMoodStreak(entries, today)` invariata nella firma, nuova semantica "grazia fino a ieri".

- [ ] **Step 1: Aggiorna i test (falliscono per i nuovi casi)**

In `test/features/stats/stats_engine_test.dart`, mantieni il test esistente (oggi registrato → conta da oggi) e AGGIUNGI:
```dart
  test('streak con grazia: oggi non registrato, conta fino a ieri', () {
    final today = DateTime(2026, 6, 21, 10); // oggi NON registrato
    final entries = [
      at(DateTime(2026, 6, 20, 9), MoodScore.good),
      at(DateTime(2026, 6, 19, 9), MoodScore.no),
      // 18 mancante
      at(DateTime(2026, 6, 17, 9), MoodScore.good),
    ];
    expect(currentMoodStreak(entries, today), 2); // 20 e 19
  });

  test('streak 0 se mancano sia oggi sia ieri', () {
    final today = DateTime(2026, 6, 21, 10);
    final entries = [at(DateTime(2026, 6, 19, 9), MoodScore.good)]; // 21 e 20 mancanti
    expect(currentMoodStreak(entries, today), 0);
  });
```

- [ ] **Step 2: Esegui (FALLISCE sui nuovi casi)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/stats/stats_engine_test.dart`
Expected: FAIL sui due nuovi test.

- [ ] **Step 3: Implementa la grazia**

Sostituisci il corpo di `currentMoodStreak` in `lib/features/stats/stats_engine.dart`:
```dart
int currentMoodStreak(List<MoodEntry> entries, DateTime today) {
  final days = entries.map((e) => dateKey(e.timestamp)).toSet();
  var cursor = DateTime(today.year, today.month, today.day);
  // Grazia: se oggi non è registrato, parti da ieri.
  if (!days.contains(dateKey(cursor))) {
    cursor = cursor.subtract(const Duration(days: 1));
    if (!days.contains(dateKey(cursor))) return 0; // saltati sia oggi sia ieri
  }
  var streak = 0;
  while (days.contains(dateKey(cursor))) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/stats/stats_engine_test.dart && flutter analyze
```
Expected: PASS (tutti, inclusi i nuovi), analyze pulito.
```bash
git add lib/features/stats/stats_engine.dart test/features/stats/stats_engine_test.dart
git commit -m "feat: streak con grazia fino a ieri (decisione committente)"
```

---

### Task 2: Validazione titolo abitudine

**Files:**
- Modify: `lib/features/habits/add_habit_screen.dart`
- Test: `test/features/habits/add_habit_screen_test.dart` (aggiungi un test)

**Interfaces:**
- Produces: `AddHabitScreen` con bottone "Salva" disabilitato (e `_save` no-op) se il titolo è vuoto (dopo trim).

- [ ] **Step 1: Aggiungi il test (fallisce)**

In `test/features/habits/add_habit_screen_test.dart` aggiungi:
```dart
  testWidgets('non salva con titolo vuoto', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repo),
          notificationSchedulerProvider.overrideWithValue(scheduler),
        ],
        child: const MaterialApp(home: Scaffold(body: AddHabitScreen())),
      ));
      // nessun titolo inserito
      await tester.tap(find.text('Salva'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    expect(HabitRepository(box).getAll(), isEmpty);
  });
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/habits/add_habit_screen_test.dart`
Expected: FAIL (oggi salva un'abitudine senza titolo).

- [ ] **Step 3: Implementa**

In `lib/features/habits/add_habit_screen.dart`:
- rendi reattivo lo stato del titolo: nel `initState`/build, o più semplicemente, calcola `final canSave = _title.text.trim().isNotEmpty;` in `build` e ascolta i cambi del controller. Implementazione minima: aggiungi un listener nel `initState` che fa `setState`:
```dart
  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }
```
- in `_save`, guardia iniziale:
```dart
  Future<void> _save() async {
    if (_title.text.trim().isEmpty) return;
    // ... resto invariato, usando _title.text.trim() come title ...
  }
```
- e il bottone:
```dart
          FilledButton(
            onPressed: _title.text.trim().isEmpty ? null : _save,
            child: const Text('Salva'),
          ),
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/habits/add_habit_screen_test.dart && flutter analyze
```
Expected: PASS (incluso il nuovo + quello esistente che inserisce un titolo), analyze pulito.
```bash
git add lib/features/habits/add_habit_screen.dart test/features/habits/add_habit_screen_test.dart
git commit -m "fix: AddHabitScreen non salva abitudini senza titolo"
```

---

### Task 3: Refresh reattivo (refreshTickProvider)

**Files:**
- Modify: `lib/app/providers.dart` (aggiungi `refreshTickProvider`)
- Modify: `lib/features/habits/habit_checklist.dart` (watch tick + bump su toggle)
- Modify: `lib/features/habits/add_habit_screen.dart` (bump su save)
- Modify: `lib/features/mood/mood_check_in.dart` (bump su select)
- Modify: `lib/features/home/home_page.dart` (watch tick)
- Modify: `lib/features/stats/stats_page.dart` (watch tick)
- Test: `test/features/habits/habit_checklist_test.dart` (aggiungi un test di reattività)

**Interfaces:**
- Produces: `final refreshTickProvider = StateProvider<int>((ref) => 0);` — incrementato a ogni mutazione locale; osservato dalle viste di lettura per rigenerarsi.

- [ ] **Step 1: Aggiungi il test di reattività (fallisce)**

In `test/features/habits/habit_checklist_test.dart` aggiungi:
```dart
  testWidgets('si aggiorna quando il refresh tick cambia', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(harness());
      await tester.pump();
      // aggiungo un'abitudine DOPO il primo render
      await repo.upsert(daily('h1', 'Bere acqua'));
      // bump del tick tramite il container del widget
      final ctx = tester.element(find.byType(HabitChecklist));
      final container = ProviderScope.containerOf(ctx);
      container.read(refreshTickProvider.notifier).state++;
      await tester.pump();
    });
    await tester.pump();
    expect(find.text('Bere acqua'), findsOneWidget);
  });
```
> Import necessari nel test: `package:open_well_being/app/providers.dart` (già presente).

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/habits/habit_checklist_test.dart`
Expected: FAIL (refreshTickProvider non esiste / la checklist non si aggiorna).

- [ ] **Step 3: Implementa**

In `lib/app/providers.dart` aggiungi (senza toccare il resto):
```dart
/// Contatore incrementato a ogni mutazione locale dei dati; le viste di lettura
/// lo osservano per rigenerarsi (reattività leggera senza repository stream).
final refreshTickProvider = StateProvider<int>((ref) => 0);
```

In `lib/features/habits/habit_checklist.dart`:
- in cima a `build` aggiungi `ref.watch(refreshTickProvider);` (per sottoscrivere).
- in `_toggle`, dopo `setCompletion(...)`, aggiungi `ref.read(refreshTickProvider.notifier).state++;` (prima/insieme al `setState`).

In `lib/features/habits/add_habit_screen.dart`: in `_save`, dopo `upsert(...)` (e l'eventuale schedule), aggiungi `ref.read(refreshTickProvider.notifier).state++;` prima del `pop`.

In `lib/features/mood/mood_check_in.dart`: in `_select`, dopo `add(...)`, aggiungi `ref.read(refreshTickProvider.notifier).state++;`.

In `lib/features/home/home_page.dart`: all'inizio di `build` aggiungi `ref.watch(refreshTickProvider);`.

In `lib/features/stats/stats_page.dart`: all'inizio di `build` aggiungi `ref.watch(refreshTickProvider);`.

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`, tutti verdi; analyze pulito.

- [ ] **Step 5: Commit**

```bash
git add lib/app/providers.dart lib/features/habits/habit_checklist.dart lib/features/habits/add_habit_screen.dart lib/features/mood/mood_check_in.dart lib/features/home/home_page.dart lib/features/stats/stats_page.dart test/features/habits/habit_checklist_test.dart
git commit -m "feat: refresh reattivo via refreshTickProvider (Home/checklist/statistiche)"
```

---

### Task 4: Cablaggio AddDetailsScreen (update via logId)

**Files:**
- Modify: `lib/domain/models/mood_entry.dart` (aggiungi `copyWith`)
- Modify: `lib/features/mood/add_details_screen.dart` (parametro `existingLogId`; update)
- Modify: `lib/features/mood/mood_check_in.dart` (bottone "Aggiungi dettagli" → AddDetailsScreen con logId)
- Test: `test/domain/models/models_test.dart` (test copyWith)
- Test: `test/features/mood/add_details_screen_test.dart` (update non duplica)
- Test: `test/features/mood/mood_check_in_test.dart` (bottone presente dopo il check-in)

**Interfaces:**
- Produces:
  - `MoodEntry copyWith({MoodScore?, List<TriggerTag>?, String? journalNote, String? sentimentAnalyzed})` (mantiene `logId`, `timestamp`, `schemaVersion`).
  - `AddDetailsScreen({required moodScore, String? existingLogId})`: se `existingLogId != null`, aggiorna l'entry esistente (`repo.add(existing.copyWith(...))`), altrimenti crea.
  - `MoodCheckIn`: dopo il check-in mostra "Aggiungi dettagli +" che apre `AddDetailsScreen(moodScore:, existingLogId:)` per l'entry appena creata.

- [ ] **Step 1: Scrivi i test (falliscono)**

`test/domain/models/models_test.dart` — aggiungi:
```dart
  test('MoodEntry.copyWith mantiene logId/timestamp e aggiorna i campi', () {
    final e = MoodEntry.create(moodScore: MoodScore.no);
    final c = e.copyWith(triggers: [TriggerTag.work], journalNote: 'nota');
    expect(c.logId, e.logId);
    expect(c.timestamp, e.timestamp);
    expect(c.triggers, [TriggerTag.work]);
    expect(c.journalNote, 'nota');
    expect(c.moodScore, MoodScore.no);
  });
```
(import `trigger_tag.dart` se non presente.)

`test/features/mood/add_details_screen_test.dart` — aggiungi un test che l'update NON duplica:
```dart
  testWidgets('con existingLogId aggiorna l\'entry esistente (no duplicati)', (tester) async {
    final entry = MoodEntry.create(moodScore: MoodScore.no);
    await tester.runAsync(() async {
      await repo.add(entry); // entry iniziale del check-in
      await tester.pumpWidget(ProviderScope(
        overrides: [moodRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          home: Scaffold(
            body: AddDetailsScreen(moodScore: MoodScore.no, existingLogId: entry.logId),
          ),
        ),
      ));
      await tester.tap(find.text('Lavoro'));
      await tester.tap(find.text('Salva'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    final all = MoodRepository(box).getInRange(DateTime(2000), DateTime(2100));
    expect(all.length, 1); // aggiornata, non duplicata
    expect(all.first.logId, entry.logId);
    expect(all.first.triggers, contains(TriggerTag.work));
  });
```
(import `mood_entry.dart`.)

`test/features/mood/mood_check_in_test.dart` — aggiungi:
```dart
  testWidgets('dopo il check-in mostra "Aggiungi dettagli"', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(harness());
      await tester.tap(find.bySemanticsLabel('Buono'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    expect(find.textContaining('Aggiungi dettagli'), findsOneWidget);
  });
```

- [ ] **Step 2: Esegui (FALLISCONO)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/domain/models/models_test.dart test/features/mood/add_details_screen_test.dart test/features/mood/mood_check_in_test.dart`
Expected: FAIL sui nuovi.

- [ ] **Step 3: Implementa**

In `lib/domain/models/mood_entry.dart` aggiungi il metodo (dentro la classe):
```dart
  MoodEntry copyWith({
    MoodScore? moodScore,
    List<TriggerTag>? triggers,
    String? journalNote,
    String? sentimentAnalyzed,
  }) {
    return MoodEntry(
      logId: logId,
      timestamp: timestamp,
      moodScore: moodScore ?? this.moodScore,
      triggers: triggers ?? this.triggers,
      journalNote: journalNote ?? this.journalNote,
      sentimentAnalyzed: sentimentAnalyzed ?? this.sentimentAnalyzed,
      schemaVersion: schemaVersion,
    );
  }
```
> Assicurati che il costruttore di `MoodEntry` accetti `schemaVersion` (ha già il default `kSchemaVersion`); `copyWith` lo passa esplicito col valore corrente.

In `lib/features/mood/add_details_screen.dart`:
- aggiungi il parametro `final String? existingLogId;` e al costruttore `this.existingLogId`.
- modifica `_save`:
```dart
  Future<void> _save() async {
    final repo = ref.read(moodRepositoryProvider);
    final note = _note.text.isEmpty ? null : _note.text;
    final existingId = widget.existingLogId;
    if (existingId != null) {
      final existing = repo.getById(existingId);
      if (existing != null) {
        await repo.add(existing.copyWith(triggers: _triggers.toList(), journalNote: note));
      } else {
        await repo.add(MoodEntry.create(
            moodScore: widget.moodScore, triggers: _triggers.toList(), journalNote: note));
      }
    } else {
      await repo.add(MoodEntry.create(
          moodScore: widget.moodScore, triggers: _triggers.toList(), journalNote: note));
    }
    ref.read(refreshTickProvider.notifier).state++;
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }
```
(import `refreshTickProvider` da `../../app/providers.dart` se non già importato; `MoodEntry` già importato.)

In `lib/features/mood/mood_check_in.dart`:
- conserva l'entry creata: cambia `_select` per costruire l'entry, aggiungerla, e salvarla in stato:
```dart
  MoodEntry? _saved;

  Future<void> _select(MoodScore score) async {
    final entry = MoodEntry.create(moodScore: score);
    await ref.read(moodRepositoryProvider).add(entry);
    ref.read(refreshTickProvider.notifier).state++;
    if (!mounted) return;
    setState(() => _saved = entry);
  }
```
- aggiorna la UI "saved": dove prima usavi `moodLabels[saved]`, usa `_saved!.moodScore`. Aggiungi un bottone "Aggiungi dettagli" che apre lo screen:
```dart
        if (_saved != null) ...[
          const SizedBox(height: 12),
          Text('Umore registrato: ${moodLabels[_saved!.moodScore]}'),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.edit_note),
            label: const Text('Aggiungi dettagli'),
            onPressed: () async {
              await Navigator.of(context).push<bool>(MaterialPageRoute(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: const Text('Dettagli')),
                  body: AddDetailsScreen(
                    moodScore: _saved!.moodScore,
                    existingLogId: _saved!.logId,
                  ),
                ),
              ));
              ref.read(refreshTickProvider.notifier).state++;
            },
          ),
          if (_saved!.moodScore == MoodScore.bad || _saved!.moodScore == MoodScore.no) ...[
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                title: const Text('Vuoi parlarne con Eliza? 💬'),
                onTap: widget.onTalkToEliza,
              ),
            ),
          ],
        ],
```
- aggiungi gli import: `../../app/providers.dart` (refreshTick), `../../domain/models/mood_entry.dart`, `add_details_screen.dart`.
> Nota: il tipo di `_saved` è `MoodEntry?`; rimuovi il vecchio campo `MoodScore? _saved` se presente e adatta i riferimenti.

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`, tutti verdi (inclusi i test MoodCheckIn aggiornati: lo stato salvato ora è un `MoodEntry`); analyze pulito. Se un'asserzione esistente di `mood_check_in_test` dipendeva dal vecchio stato, aggiornala al nuovo (`_saved` è un MoodEntry) senza cambiarne il senso.

- [ ] **Step 5: Commit**

```bash
git add lib/domain/models/mood_entry.dart lib/features/mood/add_details_screen.dart lib/features/mood/mood_check_in.dart test/domain/models/models_test.dart test/features/mood/add_details_screen_test.dart test/features/mood/mood_check_in_test.dart
git commit -m "feat: cablaggio AddDetailsScreen con update via logId (no doppia scrittura)"
```

---

## Verifica finale del piano

- [ ] `export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo EXIT=$?` → `EXIT=0`, tutti verdi.
- [ ] `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura debiti:** ✅ streak con grazia (Task 1), validazione titolo (Task 2), refresh reattivo (Task 3), cablaggio AddDetails + update via logId (Task 4). **Restano fuori (feature, non debiti):** UI frequenza custom abitudini; aggregazione grafico "Anno"; trigger analytics (ora SBLOCCATE dal cablaggio dettagli — candidate per un prossimo piccolo incremento).

**Scan placeholder:** ✅ nessun TBD; codice/comandi reali; note sul ripple dei test esplicite.

**Coerenza tipi:** ✅ `currentMoodStreak` (firma invariata), `refreshTickProvider`, `MoodEntry.copyWith`, `AddDetailsScreen.existingLogId`, `MoodCheckIn._saved: MoodEntry?` coerenti tra definizione e uso. `tester.runAsync` per l'I/O Hive nei widget test (lezione Piani 02/04).
