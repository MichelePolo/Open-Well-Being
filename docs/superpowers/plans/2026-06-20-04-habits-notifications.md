# Piano 04 — Abitudini & notifiche locali — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Aggiungere alla Home la gestione delle abitudini: checklist del giorno con progresso, creazione di una nuova abitudine, e l'aggancio (dietro interfaccia) ai promemoria via notifiche locali.

**Architecture:** Widget Flutter sopra `HabitRepository` (Piano 01) e i provider Riverpod (Piano 02). I promemoria passano per un'interfaccia `NotificationScheduler` (default `NoopNotificationScheduler`): il seam è testabile con un fake; l'implementazione reale `flutter_local_notifications` è un follow-up confinato al wiring. Nessuna modifica al data layer.

**Tech Stack:** Flutter, flutter_riverpod, Hive (dal Piano 01), uuid, flutter_test.

## Global Constraints

- **Abitudini applicabili oggi**: `frequency == daily` → sempre; `frequency == custom` → solo se `daysOfWeek` contiene `DateTime.now().weekday` (1=lun…7=dom). Funzione pura `habitAppliesOn(Habit, DateTime)`.
- **Completamento**: toggle salva via `HabitRepository.setCompletion(habitId, oggi, valore)`; il progresso del giorno = completate/applicabili.
- **Promemoria dietro interfaccia**: `NotificationScheduler` (default `NoopNotificationScheduler`); l'implementazione reale (plugin) è deferita. La creazione abitudine con promemoria attivo **chiama** `scheduleHabitReminder(habit)`.
- **NON modificare il data layer per i test** (lezione Piano 02): widget test che scrivono su Hive → override del repo con istanza reale su box temporaneo + `tester.runAsync`; verifica la persistenza rileggendo da una nuova istanza. MAI cambiare `lib/data`/`lib/domain`.
- **ID stabili**: nuova abitudine con `habitId` = UUID v4; `schemaVersion` = `kSchemaVersion`.
- **Accessibilità**: checkbox con label testuale (titolo abitudine); colore non unico segnale.
- **Design system**: usa il tema del Piano 02.
- **TDD**: rosso → minimo → verde → commit. `flutter analyze` pulito sui file scritti.
- Comandi flutter: prefissare `export PATH="$PATH:$HOME/development/flutter/bin"`.

---

### Task 1: NotificationScheduler (seam) + provider + `habitAppliesOn`

**Files:**
- Create: `lib/core/notifications/notification_scheduler.dart`
- Create: `lib/features/habits/habit_rules.dart`
- Modify: `lib/app/providers.dart` (aggiungi `notificationSchedulerProvider`)
- Test: `test/core/notifications/notification_scheduler_test.dart`
- Test: `test/features/habits/habit_rules_test.dart`

**Interfaces:**
- Consumes: `Habit`, `HabitFrequency` (Piano 01).
- Produces:
  - `abstract class NotificationScheduler { Future<void> scheduleHabitReminder(Habit habit); Future<void> cancelHabitReminder(String habitId); }`
  - `class NoopNotificationScheduler implements NotificationScheduler` (non fa nulla).
  - `final notificationSchedulerProvider = Provider<NotificationScheduler>((ref) => NoopNotificationScheduler());`
  - `bool habitAppliesOn(Habit habit, DateTime day)`.

- [ ] **Step 1: Scrivi i test (falliscono)**

`test/core/notifications/notification_scheduler_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/core/notifications/notification_scheduler.dart';
import 'package:open_well_being/domain/models/habit.dart';
import 'package:open_well_being/domain/schema.dart';
import 'package:open_well_being/domain/vocab/habit_enums.dart';

void main() {
  test('NoopNotificationScheduler non lancia su schedule/cancel', () async {
    final s = NoopNotificationScheduler();
    final h = Habit(
      habitId: 'h1',
      title: 'Bere acqua',
      category: HabitCategory.body,
      frequency: HabitFrequency.daily,
      daysOfWeek: const {},
      createdAt: DateTime.utc(2026, 6, 1),
      reminderEnabled: true,
      reminderTime: '09:00',
      history: const {},
      schemaVersion: kSchemaVersion,
    );
    await s.scheduleHabitReminder(h);
    await s.cancelHabitReminder('h1');
  });
}
```

`test/features/habits/habit_rules_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/domain/models/habit.dart';
import 'package:open_well_being/domain/schema.dart';
import 'package:open_well_being/domain/vocab/habit_enums.dart';
import 'package:open_well_being/features/habits/habit_rules.dart';

Habit _habit({required HabitFrequency freq, Set<int> days = const {}}) => Habit(
      habitId: 'h',
      title: 't',
      category: HabitCategory.rest,
      frequency: freq,
      daysOfWeek: days,
      createdAt: DateTime.utc(2026, 6, 1),
      reminderEnabled: false,
      reminderTime: null,
      history: const {},
      schemaVersion: kSchemaVersion,
    );

void main() {
  test('daily si applica sempre', () {
    expect(habitAppliesOn(_habit(freq: HabitFrequency.daily), DateTime(2026, 6, 20)), true);
  });

  test('custom si applica solo nei giorni indicati', () {
    // 2026-06-20 è un sabato (weekday 6)
    final sat = DateTime(2026, 6, 20);
    expect(habitAppliesOn(_habit(freq: HabitFrequency.custom, days: {6}), sat), true);
    expect(habitAppliesOn(_habit(freq: HabitFrequency.custom, days: {1, 2}), sat), false);
  });
}
```

- [ ] **Step 2: Esegui (FALLISCONO)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/core/notifications/notification_scheduler_test.dart test/features/habits/habit_rules_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/core/notifications/notification_scheduler.dart`:
```dart
import '../../domain/models/habit.dart';

abstract class NotificationScheduler {
  Future<void> scheduleHabitReminder(Habit habit);
  Future<void> cancelHabitReminder(String habitId);
}

/// Implementazione di default che non fa nulla. L'integrazione reale con
/// flutter_local_notifications è un follow-up confinato al wiring di piattaforma.
class NoopNotificationScheduler implements NotificationScheduler {
  const NoopNotificationScheduler();

  @override
  Future<void> scheduleHabitReminder(Habit habit) async {}

  @override
  Future<void> cancelHabitReminder(String habitId) async {}
}
```

`lib/features/habits/habit_rules.dart`:
```dart
import '../../domain/models/habit.dart';
import '../../domain/vocab/habit_enums.dart';

/// True se [habit] è da svolgere nel giorno [day].
bool habitAppliesOn(Habit habit, DateTime day) {
  if (habit.frequency == HabitFrequency.daily) return true;
  return habit.daysOfWeek.contains(day.weekday);
}
```

In `lib/app/providers.dart` aggiungi l'import e il provider (senza toccare il resto):
```dart
import '../core/notifications/notification_scheduler.dart';
```
```dart
final notificationSchedulerProvider =
    Provider<NotificationScheduler>((ref) => const NoopNotificationScheduler());
```

- [ ] **Step 4: Esegui (PASSANO) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/core/notifications/notification_scheduler_test.dart test/features/habits/habit_rules_test.dart && flutter analyze
```
Expected: PASS (3 test), analyze pulito.
```bash
git add lib/core/notifications lib/features/habits/habit_rules.dart lib/app/providers.dart test/core/notifications test/features/habits/habit_rules_test.dart
git commit -m "feat: NotificationScheduler seam + provider + habitAppliesOn"
```

---

### Task 2: HabitChecklist widget (lista del giorno + toggle + progresso)

**Files:**
- Create: `lib/features/habits/habit_checklist.dart`
- Test: `test/features/habits/habit_checklist_test.dart`

**Interfaces:**
- Consumes: `habitRepositoryProvider` (Piano 02), `Habit` (Piano 01), `habitAppliesOn` (Task 1), `dateKey` (Piano 03/Task 1 di P03).
- Produces:
  - `class HabitChecklist extends ConsumerStatefulWidget { const HabitChecklist({super.key, this.onAddHabit}); final VoidCallback? onAddHabit; }` — mostra le abitudini applicabili oggi come `CheckboxListTile` (titolo + spunta = completata oggi); una `LinearProgressIndicator` col progresso; un bottone "Aggiungi abitudine" che invoca `onAddHabit`. Il toggle chiama `setCompletion(habitId, oggi, valore)` e ricarica.

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/features/habits/habit_checklist_test.dart`:
```dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/core/util/dates.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/domain/models/habit.dart';
import 'package:open_well_being/domain/schema.dart';
import 'package:open_well_being/domain/vocab/habit_enums.dart';
import 'package:open_well_being/features/habits/habit_checklist.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late HabitRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_checklist');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('habit_tracker');
    repo = HabitRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  Habit daily(String id, String title) => Habit(
        habitId: id,
        title: title,
        category: HabitCategory.body,
        frequency: HabitFrequency.daily,
        daysOfWeek: const {},
        createdAt: DateTime.utc(2026, 6, 1),
        reminderEnabled: false,
        reminderTime: null,
        history: const {},
        schemaVersion: kSchemaVersion,
      );

  Widget harness() => ProviderScope(
        overrides: [habitRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: Scaffold(body: HabitChecklist())),
      );

  testWidgets('mostra le abitudini di oggi', (tester) async {
    await repo.upsert(daily('h1', 'Bere acqua'));
    await repo.upsert(daily('h2', 'Meditazione'));
    await tester.pumpWidget(harness());
    await tester.pump();
    expect(find.text('Bere acqua'), findsOneWidget);
    expect(find.text('Meditazione'), findsOneWidget);
  });

  testWidgets('spuntare una abitudine la segna completata oggi', (tester) async {
    await repo.upsert(daily('h1', 'Bere acqua'));
    await tester.pumpWidget(harness());
    await tester.pump();

    await tester.runAsync(() async {
      await tester.tap(find.byType(Checkbox).first);
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    final reread = HabitRepository(box).getById('h1');
    expect(reread!.history[dateKey(DateTime.now())], true);
  });

  testWidgets('mostra il bottone aggiungi abitudine', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    expect(find.text('Aggiungi abitudine'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/habits/habit_checklist_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/habits/habit_checklist.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/util/dates.dart';
import '../../domain/models/habit.dart';
import 'habit_rules.dart';

class HabitChecklist extends ConsumerStatefulWidget {
  const HabitChecklist({super.key, this.onAddHabit});
  final VoidCallback? onAddHabit;

  @override
  ConsumerState<HabitChecklist> createState() => _HabitChecklistState();
}

class _HabitChecklistState extends ConsumerState<HabitChecklist> {
  Future<void> _toggle(Habit habit, bool value) async {
    await ref.read(habitRepositoryProvider).setCompletion(habit.habitId, DateTime.now(), value);
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final key = dateKey(today);
    final habits = ref
        .read(habitRepositoryProvider)
        .getAll()
        .where((h) => habitAppliesOn(h, today))
        .toList();
    final done = habits.where((h) => h.history[key] == true).length;
    final progress = habits.isEmpty ? 0.0 : done / habits.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Le tue abitudini', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: progress),
        const SizedBox(height: 8),
        for (final h in habits)
          CheckboxListTile(
            title: Text(h.title),
            value: h.history[key] == true,
            onChanged: (v) => _toggle(h, v ?? false),
          ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: widget.onAddHabit,
            icon: const Icon(Icons.add),
            label: const Text('Aggiungi abitudine'),
          ),
        ),
      ],
    );
  }
}
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/habits/habit_checklist_test.dart && flutter analyze
```
Expected: PASS (3 test), analyze pulito.
```bash
git add lib/features/habits/habit_checklist.dart test/features/habits/habit_checklist_test.dart
git commit -m "feat: HabitChecklist (lista del giorno, toggle, progresso)"
```

---

### Task 3: AddHabitScreen (crea abitudine + schedula promemoria)

**Files:**
- Create: `lib/features/habits/add_habit_screen.dart`
- Test: `test/features/habits/add_habit_screen_test.dart`

**Interfaces:**
- Consumes: `habitRepositoryProvider`, `notificationSchedulerProvider`, `Habit`/`HabitCategory`/`HabitFrequency`, `kSchemaVersion`, `Uuid`.
- Produces:
  - `class AddHabitScreen extends ConsumerStatefulWidget` — `TextField` titolo; `ChoiceChip` per `HabitCategory` (label IT via `habitCategoryLabels`); `SwitchListTile` "Ricevi un promemoria"; bottone "Salva" che crea `Habit(habitId: uuid, frequency: daily, daysOfWeek: {}, reminderEnabled:, reminderTime: '09:00' se attivo, history: {}, schemaVersion: kSchemaVersion)`, fa `upsert`, e se il promemoria è attivo chiama `notificationScheduler.scheduleHabitReminder(habit)`; poi `Navigator.pop(context, true)`.
  - Mappa pubblica `const habitCategoryLabels` (mentalHealth→'Salute mentale', body→'Corpo', productivity→'Produttività', rest→'Riposo').

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/features/habits/add_habit_screen_test.dart`:
```dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/core/notifications/notification_scheduler.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/domain/models/habit.dart';
import 'package:open_well_being/features/habits/add_habit_screen.dart';

class _FakeScheduler implements NotificationScheduler {
  final List<String> scheduled = [];
  @override
  Future<void> scheduleHabitReminder(Habit habit) async => scheduled.add(habit.habitId);
  @override
  Future<void> cancelHabitReminder(String habitId) async {}
}

void main() {
  late Directory tmp;
  late Box<String> box;
  late HabitRepository repo;
  late _FakeScheduler scheduler;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_addhabit');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('habit_tracker');
    repo = HabitRepository(box);
    scheduler = _FakeScheduler();
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  testWidgets('crea abitudine con promemoria e la schedula', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          habitRepositoryProvider.overrideWithValue(repo),
          notificationSchedulerProvider.overrideWithValue(scheduler),
        ],
        child: const MaterialApp(home: Scaffold(body: AddHabitScreen())),
      ));
      await tester.enterText(find.byType(TextField), 'Bere acqua');
      await tester.tap(find.text('Corpo'));
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.tap(find.text('Salva'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });

    final all = HabitRepository(box).getAll();
    expect(all.length, 1);
    expect(all.first.title, 'Bere acqua');
    expect(all.first.reminderEnabled, true);
    expect(scheduler.scheduled, contains(all.first.habitId));
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/habits/add_habit_screen_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/habits/add_habit_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../domain/models/habit.dart';
import '../../domain/schema.dart';
import '../../domain/vocab/habit_enums.dart';

const Map<HabitCategory, String> habitCategoryLabels = {
  HabitCategory.mentalHealth: 'Salute mentale',
  HabitCategory.body: 'Corpo',
  HabitCategory.productivity: 'Produttività',
  HabitCategory.rest: 'Riposo',
};

class AddHabitScreen extends ConsumerStatefulWidget {
  const AddHabitScreen({super.key});

  @override
  ConsumerState<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends ConsumerState<AddHabitScreen> {
  final TextEditingController _title = TextEditingController();
  HabitCategory _category = HabitCategory.mentalHealth;
  bool _reminder = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final habit = Habit(
      habitId: const Uuid().v4(),
      title: _title.text,
      category: _category,
      frequency: HabitFrequency.daily,
      daysOfWeek: const {},
      createdAt: DateTime.now(),
      reminderEnabled: _reminder,
      reminderTime: _reminder ? '09:00' : null,
      history: const {},
      schemaVersion: kSchemaVersion,
    );
    await ref.read(habitRepositoryProvider).upsert(habit);
    if (_reminder) {
      await ref.read(notificationSchedulerProvider).scheduleHabitReminder(habit);
    }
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
          TextField(
            controller: _title,
            decoration: const InputDecoration(
              labelText: 'Cosa vuoi far diventare un\'abitudine?',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              for (final entry in habitCategoryLabels.entries)
                ChoiceChip(
                  label: Text(entry.value),
                  selected: _category == entry.key,
                  onSelected: (_) => setState(() => _category = entry.key),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Ricevi un promemoria'),
            value: _reminder,
            onChanged: (v) => setState(() => _reminder = v),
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
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/habits/add_habit_screen_test.dart && flutter analyze
```
Expected: PASS (1 test), analyze pulito.
```bash
git add lib/features/habits/add_habit_screen.dart test/features/habits/add_habit_screen_test.dart
git commit -m "feat: AddHabitScreen (crea abitudine + schedula promemoria)"
```

---

### Task 4: Integrazione nella HomePage (+ aggiornamento test che la renderizzano)

**Files:**
- Modify: `lib/features/home/home_page.dart` (aggiungi `HabitChecklist` + navigazione ad `AddHabitScreen`)
- Test: `test/features/home/home_page_test.dart` (aggiorna)
- Modify (test ripple): `test/features/shell/app_shell_test.dart`, `test/app/app_root_test.dart`, `test/smoke_test.dart` (override anche `habitRepositoryProvider`)

**Interfaces:**
- Consumes: `HabitChecklist` (Task 2), `AddHabitScreen` (Task 3), `habitRepositoryProvider`.
- Produces: `HomePage` mostra, sotto la sezione umore e prima del suggerimento, un `HabitChecklist(onAddHabit: ...)` che apre `AddHabitScreen` via `Navigator.push` e ricarica al ritorno.

- [ ] **Step 1: Aggiorna/scrivi i test (falliscono)**

In `test/features/home/home_page_test.dart`, aggiorna l'`harness` per fornire un `habitRepositoryProvider` reale su box temporaneo (oltre al `moodRepositoryProvider`), e aggiungi un test:
```dart
  testWidgets('la Home mostra la checklist delle abitudini', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pump();
    expect(find.text('Le tue abitudini'), findsOneWidget);
    expect(find.text('Aggiungi abitudine'), findsOneWidget);
  });
```
> L'`harness` esistente apre già un box `mood_logs`; aggiungi nello stesso `setUp` un box `habit_tracker` e un `HabitRepository`, e includi `habitRepositoryProvider.overrideWithValue(habitRepo)` negli override del `ProviderScope`.

Nei test che renderizzano l'`AppShell` (quindi la `HomePage`) — `test/features/shell/app_shell_test.dart`, `test/app/app_root_test.dart` (caso "completato"), `test/smoke_test.dart` — aggiungi `habitRepositoryProvider.overrideWithValue(<HabitRepository su box temporaneo>)` agli override esistenti, con il relativo box nel `setUp`. NON cambiare le asserzioni esistenti.

- [ ] **Step 2: Esegui (FALLISCONO o errori di provider mancante)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test`
Expected: FAIL sui nuovi/aggiornati.

- [ ] **Step 3: Implementa l'integrazione**

In `lib/features/home/home_page.dart`:
- aggiungi gli import:
```dart
import '../habits/habit_checklist.dart';
import '../habits/add_habit_screen.dart';
```
- inserisci, tra la sezione umore e la card "Suggerimento del giorno", un `HabitChecklist` con navigazione. Poiché la navigazione richiede il `BuildContext`, usa il `context` già disponibile in `build`:
```dart
          const SizedBox(height: 24),
          HabitChecklist(
            onAddHabit: () async {
              await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => const Scaffold(body: SafeArea(child: AddHabitScreen())),
                ),
              );
            },
          ),
```
(Mantieni la card "Suggerimento del giorno" dopo la checklist.)

> Nota: `HomePage` è un `ConsumerWidget`; dopo il ritorno da `AddHabitScreen` la `HabitChecklist` (ConsumerStatefulWidget) ricarica da sé al prossimo build quando viene ricostruita. Per garantire l'aggiornamento immediato della lista dopo l'aggiunta, è accettabile in questo piano che la nuova abitudine compaia alla successiva ricostruzione della Home (es. cambio tab e ritorno). Un refresh reattivo è un follow-up.

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test && flutter analyze
```
Expected: tutti verdi, analyze pulito.

- [ ] **Step 5: Commit**

```bash
git add lib/features/home/home_page.dart test/
git commit -m "feat: integra HabitChecklist e AddHabit nella HomePage"
```

---

## Verifica finale del piano

- [ ] `export PATH="$PATH:$HOME/development/flutter/bin"; flutter test` → tutti verdi.
- [ ] `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura spec:** ✅ checklist del giorno + progresso (Task 2), creazione abitudine (Task 3), promemoria dietro interfaccia (Task 1+3), integrazione Home (Task 4), `habitAppliesOn` (Task 1). Fuori scope (follow-up): impl reale `flutter_local_notifications`; abitudini a frequenza personalizzata (UI giorni) nella creazione; refresh reattivo immediato della lista dopo l'aggiunta; cablaggio di `AddDetailsScreen` (debito del Piano 03).

**Scan placeholder:** ✅ nessun TBD; codice/comandi reali. Le note sui ripple ai test esistenti sono esplicite.

**Coerenza tipi:** ✅ `NotificationScheduler`/`notificationSchedulerProvider`, `habitAppliesOn`, `HabitChecklist.onAddHabit`, `AddHabitScreen`, `habitCategoryLabels` coerenti tra definizione e uso; `habitRepositoryProvider` (Piano 02) usato con override reale + `tester.runAsync` per i test che scrivono.
