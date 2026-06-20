# Piano 03 — Home: Mood check-in & diario — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rendere la Home operativa per il loop quotidiano dell'umore: check-in rapido (5 stati), aggiunta di trigger e nota di diario, riepilogo del giorno e banner empatico verso la chat quando l'umore è basso.

**Architecture:** Widget Flutter sopra il data layer cifrato (Piano 01) e i provider Riverpod (Piano 02). I widget leggono/scrivono `MoodEntry` via `moodRepositoryProvider`. La Home decide tra "check-in" e "riepilogo" leggendo i mood di oggi. Nessuna modifica al data layer.

**Tech Stack:** Flutter, flutter_riverpod, Hive (dal Piano 01), flutter_test.

## Global Constraints

- **Scala umore 1-5** = `MoodScore` (bad..amazing); il check-in salva un `MoodEntry` via `MoodEntry.create(...)` (ID UUID, timestamp ora).
- **Banner chat solo per umore basso (1-2)** — `MoodScore.bad`/`MoodScore.no` (decisione committente, R11/H3). Per umore ≥3 nessun banner.
- **Local-first**: tutto via repository locali; nessuna rete.
- **NON modificare il data layer per far passare i test** (lezione Piano 02): se un widget test scrive su Hive, sovrascrivi `moodRepositoryProvider` con una `MoodRepository` reale su box temporaneo e avvolgi le interazioni che scrivono in `tester.runAsync`; verifica la persistenza rileggendo da una **nuova** istanza di repository sullo stesso box. Per i test di solo routing/visualizzazione usa override di provider con dati pre-impostati.
- **Accessibilità**: ogni icona-umore ha una label semantica (Pessimo/No/Neutro/Buono/Fantastico); colore mai unico segnale.
- **Design system**: usa `AppColors`/`buildAppTheme` del Piano 02.
- **TDD**: test rosso → implementazione minima → verde → commit.
- Comandi flutter: prefissare `export PATH="$PATH:$HOME/development/flutter/bin"`. `flutter analyze` pulito sui file scritti.

---

### Task 1: `dayBounds` util + MoodRepository query "di oggi"

**Files:**
- Modify: `lib/core/util/dates.dart` (aggiungi `dayBounds`)
- Test: `test/core/util/dates_test.dart`

**Interfaces:**
- Consumes: nulla di nuovo.
- Produces: `(_DateTime start, DateTime end) dayBounds(DateTime day)` → inizio (00:00:00.000) e fine (23:59:59.999) del giorno locale di `day`. Firma esatta: `({DateTime start, DateTime end}) dayBounds(DateTime day)`.

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/core/util/dates_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/core/util/dates.dart';

void main() {
  test('dayBounds ritorna inizio e fine del giorno', () {
    final b = dayBounds(DateTime(2026, 6, 20, 15, 30));
    expect(b.start, DateTime(2026, 6, 20, 0, 0, 0, 0));
    expect(b.end, DateTime(2026, 6, 20, 23, 59, 59, 999));
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/core/util/dates_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa (aggiungi in fondo a `lib/core/util/dates.dart`, senza toccare `dateKey`)**

```dart

/// Inizio (00:00:00.000) e fine (23:59:59.999) del giorno locale di [day].
({DateTime start, DateTime end}) dayBounds(DateTime day) {
  final start = DateTime(day.year, day.month, day.day);
  final end = DateTime(day.year, day.month, day.day, 23, 59, 59, 999);
  return (start: start, end: end);
}
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/core/util/dates_test.dart && flutter analyze
```
Expected: PASS (1 test), analyze pulito.
```bash
git add lib/core/util/dates.dart test/core/util/dates_test.dart
git commit -m "feat: util dayBounds (inizio/fine giornata)"
```

---

### Task 2: MoodCheckIn widget (5 stati + salvataggio + banner low-mood)

**Files:**
- Create: `lib/features/mood/mood_check_in.dart`
- Test: `test/features/mood/mood_check_in_test.dart`

**Interfaces:**
- Consumes: `moodRepositoryProvider` (Piano 02), `MoodEntry`/`MoodScore` (Piano 01), `AppColors`.
- Produces:
  - `class MoodCheckIn extends ConsumerStatefulWidget { const MoodCheckIn({super.key, this.onTalkToLivie}); final VoidCallback? onTalkToLivie; }` — mostra 5 icone-umore (con label semantica). Al tap salva `MoodEntry.create(moodScore: scelto)` via `moodRepositoryProvider`, poi mostra conferma "Umore registrato"; se lo stato è `bad`/`no` mostra un banner "Vuoi parlarne con Livie? 💬" che invoca `onTalkToLivie`.
  - Mappa pubblica `const moodLabels = {MoodScore.bad:'Pessimo', MoodScore.no:'No', MoodScore.neutral:'Neutro', MoodScore.good:'Buono', MoodScore.amazing:'Fantastico'}`.

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/features/mood/mood_check_in_test.dart`:
```dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/features/mood/mood_check_in.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late MoodRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_moodci');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('mood_logs');
    repo = MoodRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  Widget harness({VoidCallback? onTalk}) => ProviderScope(
        overrides: [moodRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(home: Scaffold(body: MoodCheckIn(onTalkToLivie: onTalk))),
      );

  testWidgets('tap su uno stato salva un MoodEntry e mostra conferma', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(harness());
      await tester.tap(find.bySemanticsLabel('Buono'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    final all = MoodRepository(box).getInRange(DateTime(2000), DateTime(2100));
    expect(all.length, 1);
    expect(all.first.moodScore, MoodScore.good);
    expect(find.textContaining('Umore registrato'), findsOneWidget);
  });

  testWidgets('umore basso mostra il banner verso Livie', (tester) async {
    var tapped = false;
    await tester.runAsync(() async {
      await tester.pumpWidget(harness(onTalk: () => tapped = true));
      await tester.tap(find.bySemanticsLabel('No'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    expect(find.textContaining('Livie'), findsOneWidget);
    await tester.tap(find.textContaining('Livie'));
    await tester.pump();
    expect(tapped, true);
  });

  testWidgets('umore alto NON mostra il banner', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(harness());
      await tester.tap(find.bySemanticsLabel('Fantastico'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    expect(find.textContaining('Livie'), findsNothing);
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/mood/mood_check_in_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/mood/mood_check_in.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/models/mood_entry.dart';
import '../../domain/vocab/mood_score.dart';

const Map<MoodScore, String> moodLabels = {
  MoodScore.bad: 'Pessimo',
  MoodScore.no: 'No',
  MoodScore.neutral: 'Neutro',
  MoodScore.good: 'Buono',
  MoodScore.amazing: 'Fantastico',
};

const Map<MoodScore, IconData> _moodIcons = {
  MoodScore.bad: Icons.sentiment_very_dissatisfied,
  MoodScore.no: Icons.sentiment_dissatisfied,
  MoodScore.neutral: Icons.sentiment_neutral,
  MoodScore.good: Icons.sentiment_satisfied,
  MoodScore.amazing: Icons.sentiment_very_satisfied,
};

class MoodCheckIn extends ConsumerStatefulWidget {
  const MoodCheckIn({super.key, this.onTalkToLivie});
  final VoidCallback? onTalkToLivie;

  @override
  ConsumerState<MoodCheckIn> createState() => _MoodCheckInState();
}

class _MoodCheckInState extends ConsumerState<MoodCheckIn> {
  MoodScore? _saved;

  Future<void> _select(MoodScore score) async {
    await ref.read(moodRepositoryProvider).add(MoodEntry.create(moodScore: score));
    if (!mounted) return;
    setState(() => _saved = score);
  }

  @override
  Widget build(BuildContext context) {
    final saved = _saved;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Come ti senti?', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final score in MoodScore.values)
              IconButton(
                icon: Icon(_moodIcons[score]),
                iconSize: 36,
                tooltip: moodLabels[score],
                onPressed: () => _select(score),
              ),
          ],
        ),
        if (saved != null) ...[
          const SizedBox(height: 12),
          Text('Umore registrato: ${moodLabels[saved]}'),
          if (saved == MoodScore.bad || saved == MoodScore.no) ...[
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                title: const Text('Vuoi parlarne con Livie? 💬'),
                onTap: widget.onTalkToLivie,
              ),
            ),
          ],
        ],
      ],
    );
  }
}
```

> Nota: `IconButton(tooltip: ...)` espone la label come semantica, quindi `find.bySemanticsLabel('Buono')` la trova.

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/mood/mood_check_in_test.dart && flutter analyze
```
Expected: PASS (3 test), analyze pulito.
```bash
git add lib/features/mood/mood_check_in.dart test/features/mood/mood_check_in_test.dart
git commit -m "feat: MoodCheckIn (5 stati, salvataggio, banner low-mood)"
```

---

### Task 3: AddDetails screen (trigger + diario)

**Files:**
- Create: `lib/features/mood/add_details_screen.dart`
- Test: `test/features/mood/add_details_screen_test.dart`

**Interfaces:**
- Consumes: `moodRepositoryProvider`, `MoodEntry`/`MoodScore`/`TriggerTag`.
- Produces:
  - `class AddDetailsScreen extends ConsumerStatefulWidget { const AddDetailsScreen({super.key, required this.moodScore}); final MoodScore moodScore; }` — `FilterChip` per i `TriggerTag` (con label IT) + `TextField` per la nota; bottone "Salva" che salva `MoodEntry.create(moodScore:, triggers:, journalNote:)` e fa `Navigator.pop(context, true)`.
  - Mappa pubblica `const triggerLabels` per i `TriggerTag` (work→'Lavoro', family→'Famiglia', relationships→'Relazioni', sleep→'Sonno', health→'Salute', finances→'Finanze', exercise→'Sport', social→'Social').

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/features/mood/add_details_screen_test.dart`:
```dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/domain/vocab/trigger_tag.dart';
import 'package:open_well_being/features/mood/add_details_screen.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late MoodRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_details');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('mood_logs');
    repo = MoodRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  testWidgets('salva mood con trigger e nota, poi pop(true)', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [moodRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          home: Scaffold(body: AddDetailsScreen(moodScore: MoodScore.no)),
        ),
      ));
      await tester.tap(find.text('Lavoro'));
      await tester.enterText(find.byType(TextField), 'giornata pesante');
      await tester.tap(find.text('Salva'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });

    final all = MoodRepository(box).getInRange(DateTime(2000), DateTime(2100));
    expect(all.length, 1);
    expect(all.first.triggers, contains(TriggerTag.work));
    expect(all.first.journalNote, 'giornata pesante');
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/mood/add_details_screen_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/mood/add_details_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/models/mood_entry.dart';
import '../../domain/vocab/mood_score.dart';
import '../../domain/vocab/trigger_tag.dart';

const Map<TriggerTag, String> triggerLabels = {
  TriggerTag.work: 'Lavoro',
  TriggerTag.family: 'Famiglia',
  TriggerTag.relationships: 'Relazioni',
  TriggerTag.sleep: 'Sonno',
  TriggerTag.health: 'Salute',
  TriggerTag.finances: 'Finanze',
  TriggerTag.exercise: 'Sport',
  TriggerTag.social: 'Social',
};

class AddDetailsScreen extends ConsumerStatefulWidget {
  const AddDetailsScreen({super.key, required this.moodScore});
  final MoodScore moodScore;

  @override
  ConsumerState<AddDetailsScreen> createState() => _AddDetailsScreenState();
}

class _AddDetailsScreenState extends ConsumerState<AddDetailsScreen> {
  final Set<TriggerTag> _triggers = {};
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await ref.read(moodRepositoryProvider).add(MoodEntry.create(
          moodScore: widget.moodScore,
          triggers: _triggers.toList(),
          journalNote: _note.text.isEmpty ? null : _note.text,
        ));
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Cosa ha influito?', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final entry in triggerLabels.entries)
                FilterChip(
                  label: Text(entry.value),
                  selected: _triggers.contains(entry.key),
                  onSelected: (_) => setState(() => _triggers.contains(entry.key)
                      ? _triggers.remove(entry.key)
                      : _triggers.add(entry.key)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Diario (opzionale)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Salva')),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/mood/add_details_screen_test.dart && flutter analyze
```
Expected: PASS (1 test), analyze pulito.
```bash
git add lib/features/mood/add_details_screen.dart test/features/mood/add_details_screen_test.dart
git commit -m "feat: AddDetailsScreen (trigger + diario)"
```

---

### Task 4: HomePage e integrazione nell'AppShell

**Files:**
- Create: `lib/features/home/home_page.dart`
- Modify: `lib/features/shell/app_shell.dart` (usa `HomePage` nel tab Home invece del placeholder)
- Test: `test/features/home/home_page_test.dart`

**Interfaces:**
- Consumes: `moodRepositoryProvider`, `MoodCheckIn` (Task 2), `dayBounds` (Task 1).
- Produces:
  - `class HomePage extends ConsumerWidget { const HomePage({super.key, this.onTalkToLivie}); final VoidCallback? onTalkToLivie; }` — saluto + : se NON c'è un mood registrato oggi mostra `MoodCheckIn`; se c'è, mostra "Umore di oggi: <label> (HH:mm)"; in fondo una card "Suggerimento del giorno" (placeholder statico).
- Modifica `AppShell`: il body del tab 0 (Home) è `HomePage(onTalkToLivie: () => setState(() => _index = 1))` (porta al tab Chat).

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/features/home/home_page_test.dart`:
```dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/domain/models/mood_entry.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/features/home/home_page.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late MoodRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_home');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('mood_logs');
    repo = MoodRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  Widget harness() => ProviderScope(
        overrides: [moodRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: Scaffold(body: HomePage())),
      );

  testWidgets('senza mood di oggi mostra il check-in', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    expect(find.text('Come ti senti?'), findsOneWidget);
    expect(find.textContaining('Suggerimento'), findsOneWidget);
  });

  testWidgets('con un mood di oggi mostra il riepilogo', (tester) async {
    await repo.add(MoodEntry.create(moodScore: MoodScore.good));
    await tester.pumpWidget(harness());
    await tester.pump();
    expect(find.textContaining('Umore di oggi'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/home/home_page_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/home/home_page.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/util/dates.dart';
import '../../domain/models/mood_entry.dart';
import '../mood/mood_check_in.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key, this.onTalkToLivie});
  final VoidCallback? onTalkToLivie;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bounds = dayBounds(DateTime.now());
    final todays = ref.watch(moodRepositoryProvider).getInRange(bounds.start, bounds.end);
    final MoodEntry? latest = todays.isEmpty ? null : todays.last;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ciao 👋', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          if (latest == null)
            MoodCheckIn(onTalkToLivie: onTalkToLivie)
          else
            Text(
              'Umore di oggi: ${moodLabels[latest.moodScore]} '
              '(${latest.timestamp.hour.toString().padLeft(2, '0')}:'
              '${latest.timestamp.minute.toString().padLeft(2, '0')})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          const SizedBox(height: 24),
          const Card(
            child: ListTile(
              title: Text('Suggerimento del giorno'),
              subtitle: Text('Gestire l\'ansia da prestazione · 3 min'),
            ),
          ),
        ],
      ),
    );
  }
}
```

Modifica `lib/features/shell/app_shell.dart`: importa `HomePage` e sostituisci il body quando `_index == 0`. Cambia la riga `body: PlaceholderPage(_labels[_index]),` con:
```dart
      body: _index == 0
          ? HomePage(onTalkToLivie: () => setState(() => _index = 1))
          : PlaceholderPage(_labels[_index]),
```
e aggiungi in testa `import '../home/home_page.dart';`.

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test && flutter analyze
```
Expected: tutti verdi (inclusi i test della shell del Piano 02, che ora ha la Home reale — se un test della shell cercava "Contenuto: Home" aggiornalo: la Home reale mostra "Come ti senti?"/"Ciao 👋". Aggiorna SOLO quell'asserzione, senza cambiare i requisiti di navigazione). analyze pulito.

> **Nota (coerenza con Piano 02):** il test `test/features/shell/app_shell_test.dart` verificava il body iniziale tramite il placeholder. Ora il tab Home mostra `HomePage`. Aggiorna l'asserzione del body iniziale (es. verifica `find.text('Come ti senti?')` o `find.byType(HomePage)`); l'`AppShell` ora richiede un `ProviderScope` con `moodRepositoryProvider` sovrascritto nel test (usa un box Hive temporaneo come negli altri test). Mantieni verdi i 3 test della shell.

- [ ] **Step 5: Commit**

```bash
git add lib/features/home lib/features/shell/app_shell.dart test/features/home test/features/shell/app_shell_test.dart
git commit -m "feat: HomePage (check-in/riepilogo + suggerimento) integrata nell'AppShell"
```

---

## Verifica finale del piano

- [ ] `export PATH="$PATH:$HOME/development/flutter/bin"; flutter test` → tutti verdi.
- [ ] `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura spec:** ✅ check-in 5 stati (Task 2), trigger+diario (Task 3), riepilogo del giorno (Task 4), banner low-mood 1-2 (Task 2/4), integrazione Home in AppShell (Task 4). Fuori scope (piani successivi): abitudini + notifiche (Piano 04), statistiche (Piano 05), contenuti reali del suggerimento.

**Scan placeholder:** ✅ nessun TBD; codice/comandi reali in ogni step. Le note di aggiornamento ai test esistenti (shell) sono esplicite.

**Coerenza tipi:** ✅ `dayBounds`, `MoodCheckIn`/`onTalkToLivie`, `moodLabels`, `AddDetailsScreen.moodScore`, `HomePage.onTalkToLivie` coerenti tra definizione e uso. `moodRepositoryProvider` (Piano 02) usato con override reale + `tester.runAsync` per i test che scrivono.
