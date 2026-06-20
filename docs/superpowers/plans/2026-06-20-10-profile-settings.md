# Piano 10 — Profilo, Impostazioni & Provider — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Completare la roadmap con il pannello Impostazioni/Profilo: pagina "Info sul Progetto", export e cancellazione dei dati locali (privacy), e la preferenza del provider AI (on-device di default / BYO-key opt-in), il tutto raggiungibile dall'icona Profilo.

**Architecture:** Pagine *pushed route* (con proprio Scaffold). Un `DataPortabilityService` legge i repository per l'export JSON e li svuota per il delete-all (aggiunto `clear()` ai repository). La preferenza provider è persistita in `UserProfile` (`aiProviderId`); la chiamata cloud reale del BYO-key e il cablaggio di Gemma restano DEFERITI dietro `AIProvider`.

**Tech Stack:** Flutter, flutter_riverpod, Hive, flutter_test.

## Global Constraints

- **Privacy/local-first concreto**: l'utente può **esportare** tutti i suoi dati (JSON) e **cancellarli** del tutto (con conferma).
- **Pushed route con proprio Scaffold**: Settings/Info/Export sono route navigate (non tab) → possono avere Scaffold/AppBar propri (a differenza delle pagine-tab; lezione P07/P08).
- **Eccezioni consentite al data layer** (feature legittime, con test): aggiungere `Future<void> clear()` a `MoodRepository`/`HabitRepository`/`ProfileRepository` (per il delete-all) e un campo `aiProviderId` a `UserProfile` (preferenza provider). Nessun'altra modifica a `lib/data`/`lib/domain`.
- **BYO-key**: opt-in con **consenso esplicito** (ADR-004); in questo piano si persiste la *preferenza* e si mostra il consenso. L'input della chiave + la chiamata cloud reale + il cablaggio Gemma restano deferiti dietro `AIProvider`.
- Test che scrivono su Hive nei `testWidgets` dentro `tester.runAsync`. TDD; `flutter analyze` pulito. Comandi flutter: prefissare `export PATH="$PATH:$HOME/development/flutter/bin"`. Suite intera con `timeout 420`.

---

### Task 1: InfoPage ("Info sul Progetto")

**Files:**
- Create: `lib/features/settings/info_page.dart`
- Test: `test/features/settings/info_page_test.dart`

**Interfaces:**
- Produces: `class InfoPage extends StatelessWidget { const InfoPage({super.key}); }` — Scaffold con AppBar "Info sul Progetto"; testo su missione (app gratuita, open-source, privacy local-first) e disclaimer (non è un servizio medico né di crisi).

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/features/settings/info_page_test.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/settings/info_page.dart';

void main() {
  testWidgets('mostra missione e disclaimer', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: InfoPage()));
    expect(find.text('Info sul Progetto'), findsWidgets);
    expect(find.textContaining('gratuita'), findsWidgets);
    expect(find.textContaining('non è un servizio medico'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/settings/info_page_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/settings/info_page.dart`:
```dart
import 'package:flutter/material.dart';

class InfoPage extends StatelessWidget {
  const InfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Info sul Progetto')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text('Open Well-Being', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 12),
          Text('Un\'app gratuita e open-source per il benessere mentale. '
              'I tuoi dati restano sul tuo dispositivo: nessun account obbligatorio, '
              'nessuna pubblicità, nessun tracciamento.'),
          SizedBox(height: 16),
          Text('Privacy', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('In modalità ospite i tuoi diari e umori non lasciano mai il telefono.'),
          SizedBox(height: 16),
          Text('Importante', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('Open Well-Being non è un servizio medico né un servizio di emergenza. '
              'In caso di crisi, contatta un professionista o i numeri di emergenza.'),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/settings/info_page_test.dart && flutter analyze
```
Expected: PASS (1 test), analyze pulito.
```bash
git add lib/features/settings/info_page.dart test/features/settings/info_page_test.dart
git commit -m "feat: InfoPage (Info sul Progetto + disclaimer)"
```

---

### Task 2: clear() sui repository + DataPortabilityService (export/delete)

**Files:**
- Modify: `lib/data/mood_repository.dart` (aggiungi `clear()`)
- Modify: `lib/data/habit_repository.dart` (aggiungi `clear()`)
- Modify: `lib/data/profile_repository.dart` (aggiungi `clear()`)
- Create: `lib/features/settings/data_portability.dart`
- Test: `test/features/settings/data_portability_test.dart`

**Interfaces:**
- Produces:
  - `Future<void> clear()` su ciascun repository (`=> _box.clear()` → ritorna il numero ma esponi `Future<void>`).
  - `class DataPortabilityService { DataPortabilityService(this._mood, this._habit, this._profile); Future<String> exportToJson(); Future<void> deleteAll(); }` — export: mappa `{profile, moods, habits}` serializzata in JSON; deleteAll: `clear()` su tutti e tre.
  - `final dataPortabilityProvider = Provider<DataPortabilityService>((ref) => DataPortabilityService(ref.read(moodRepositoryProvider), ref.read(habitRepositoryProvider), ref.read(profileRepositoryProvider)));`

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/features/settings/data_portability_test.dart`:
```dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/data/profile_repository.dart';
import 'package:open_well_being/domain/models/mood_entry.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/features/settings/data_portability.dart';

void main() {
  late Directory tmp;
  late Box<String> moodBox, habitBox, profileBox;
  late DataPortabilityService svc;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_dp');
    Hive.init(tmp.path);
    moodBox = await Hive.openBox<String>('mood_logs');
    habitBox = await Hive.openBox<String>('habit_tracker');
    profileBox = await Hive.openBox<String>('user_profile');
    svc = DataPortabilityService(
      MoodRepository(moodBox), HabitRepository(habitBox), ProfileRepository(profileBox));
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  test('exportToJson include i mood salvati', () async {
    await MoodRepository(moodBox).add(MoodEntry.create(moodScore: MoodScore.good));
    final json = await svc.exportToJson();
    final map = jsonDecode(json) as Map<String, dynamic>;
    expect(map.containsKey('moods'), true);
    expect((map['moods'] as List).length, 1);
    expect(map.containsKey('profile'), true);
    expect(map.containsKey('habits'), true);
  });

  test('deleteAll svuota tutti i box', () async {
    await MoodRepository(moodBox).add(MoodEntry.create(moodScore: MoodScore.bad));
    await ProfileRepository(profileBox).loadOrCreateGuest(); // crea profilo
    await svc.deleteAll();
    expect(moodBox.isEmpty, true);
    expect(habitBox.isEmpty, true);
    expect(profileBox.isEmpty, true);
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/settings/data_portability_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

In ciascun repository aggiungi (esempio per `MoodRepository`, analogo per gli altri):
```dart
  Future<void> clear() => _box.clear();
```
(`Box.clear()` ritorna `Future<int>`; esporre `Future<void>` va bene — l'`=>` con tipo di ritorno `Future<void>` accetta il `Future<int>`.)

`lib/features/settings/data_portability.dart`:
```dart
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/habit_repository.dart';
import '../../data/mood_repository.dart';
import '../../data/profile_repository.dart';

class DataPortabilityService {
  DataPortabilityService(this._mood, this._habit, this._profile);
  final MoodRepository _mood;
  final HabitRepository _habit;
  final ProfileRepository _profile;

  Future<String> exportToJson() async {
    final profile = await _profile.loadOrCreateGuest();
    final moods = _mood
        .getInRange(DateTime.utc(1970), DateTime.utc(9999))
        .map((m) => m.toJson())
        .toList();
    final habits = _habit.getAll().map((h) => h.toJson()).toList();
    return jsonEncode({
      'profile': profile.toJson(),
      'moods': moods,
      'habits': habits,
    });
  }

  Future<void> deleteAll() async {
    await _mood.clear();
    await _habit.clear();
    await _profile.clear();
  }
}

final dataPortabilityProvider = Provider<DataPortabilityService>(
  (ref) => DataPortabilityService(
    ref.read(moodRepositoryProvider),
    ref.read(habitRepositoryProvider),
    ref.read(profileRepositoryProvider),
  ),
);
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/settings/data_portability_test.dart && flutter analyze
```
Expected: PASS (2 test), analyze pulito.
```bash
git add lib/data/mood_repository.dart lib/data/habit_repository.dart lib/data/profile_repository.dart lib/features/settings/data_portability.dart test/features/settings/data_portability_test.dart
git commit -m "feat: clear() sui repository + DataPortabilityService (export/delete dati)"
```

---

### Task 3: SettingsPage + collegamento all'icona Profilo

**Files:**
- Create: `lib/features/settings/settings_page.dart`
- Modify: `lib/features/shell/app_shell.dart` (icona Profilo → `SettingsPage`)
- Test: `test/features/settings/settings_page_test.dart`
- Test (ripple): `test/features/shell/app_shell_test.dart`

**Interfaces:**
- Consumes: `profileRepositoryProvider`, `dataPortabilityProvider`, `InfoPage`.
- Produces: `class SettingsPage extends ConsumerStatefulWidget` — Scaffold "Impostazioni"; mostra lo stato profilo (ospite/obiettivi), uno `SwitchListTile` "Notifiche" (persiste via `profileRepositoryProvider`), una voce "Info sul Progetto" (→ `InfoPage`), "Esporta i miei dati" (mostra il JSON in un dialog/SnackBar) e "Cancella tutti i dati" (dialog di conferma → `dataPortabilityProvider.deleteAll()`).

- [ ] **Step 1: Scrivi i test (falliscono)**

`test/features/settings/settings_page_test.dart`:
```dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/profile_repository.dart';
import 'package:open_well_being/features/settings/info_page.dart';
import 'package:open_well_being/features/settings/settings_page.dart';

void main() {
  late Directory tmp;
  late Box<String> moodBox, habitBox, profileBox;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_settings');
    Hive.init(tmp.path);
    moodBox = await Hive.openBox<String>('mood_logs');
    habitBox = await Hive.openBox<String>('habit_tracker');
    profileBox = await Hive.openBox<String>('user_profile');
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  Widget harness() {
    // override repos su box temporanei
    return ProviderScope(
      overrides: [
        moodRepositoryProvider.overrideWith((ref) => throw UnimplementedError()),
      ],
      child: const MaterialApp(home: SettingsPage()),
    );
  }
  // NOTA: vedi sotto — usa override REALI

  testWidgets('mostra Impostazioni e apre Info sul Progetto', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(ProfileRepository(profileBox)),
      ],
      child: const MaterialApp(home: SettingsPage()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Impostazioni'), findsOneWidget);
    await tester.tap(find.text('Info sul Progetto'));
    await tester.pumpAndSettle();
    expect(find.byType(InfoPage), findsOneWidget);
  });
}
```
> NOTA per l'implementer: rimuovi la funzione `harness()` di esempio sopra; usa direttamente il `ProviderScope` con `profileRepositoryProvider.overrideWithValue(ProfileRepository(profileBox))` (e, dove serve, gli altri repo). Se `SettingsPage` legge il profilo in `initState`/async, avvolgi il caricamento in `tester.runAsync` o usa `pumpAndSettle`. Aggiungi anche un test per "Cancella tutti i dati" → conferma → chiama deleteAll (puoi verificare che dopo conferma i box risultino vuoti, dentro `tester.runAsync`).

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/settings/settings_page_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/settings/settings_page.dart`: `ConsumerStatefulWidget` che in `initState` carica il profilo (`loadOrCreateGuest`) in stato locale; build mostra:
- `Scaffold(appBar: AppBar(title: const Text('Impostazioni')))`.
- riepilogo profilo (es. "Modalità: ospite" + numero obiettivi).
- `SwitchListTile('Notifiche')` legato a `profile.notificationsEnabled`; on change salva `profileRepositoryProvider.save(profile.copyWith(notificationsEnabled: v))` e aggiorna lo stato.
- `ListTile('Info sul Progetto')` → `Navigator.push(InfoPage())`.
- `ListTile('Esporta i miei dati')` → `await dataPortabilityProvider.exportToJson()` e mostra il risultato (es. `showDialog` con il testo, o `SnackBar('Dati esportati')`).
- `ListTile('Cancella tutti i dati')` → `showDialog` di conferma; se confermato `await dataPortabilityProvider.deleteAll()` + feedback.

Usa `ref.read(...)` per le azioni. Gestisci `if (!mounted) return` dopo gli await. (Codice completo a discrezione dell'implementer, rispettando le interfacce sopra.)

In `lib/features/shell/app_shell.dart`: importa `../settings/settings_page.dart` e cambia l'`onPressed` dell'IconButton Profilo (leading, oggi `() {}`) in:
```dart
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SettingsPage()),
          ),
```

> **Ripple:** in `test/features/shell/app_shell_test.dart`, se utile, aggiungi un test "toccando Profilo si apre Impostazioni" (`find.byTooltip('Profilo')` → `find.text('Impostazioni')`). NON cambiare le asserzioni esistenti.

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`, tutti verdi; analyze pulito.

- [ ] **Step 5: Commit**

```bash
git add lib/features/settings/settings_page.dart lib/features/shell/app_shell.dart test/features/settings/settings_page_test.dart test/features/shell/app_shell_test.dart
git commit -m "feat: SettingsPage (profilo, notifiche, info, export/delete) + icona Profilo"
```

---

### Task 4: Preferenza provider AI (on-device / BYO-key opt-in)

**Files:**
- Modify: `lib/domain/models/user_profile.dart` (campo `aiProviderId`)
- Modify: `lib/features/settings/settings_page.dart` (sezione "Assistente AI")
- Test: `test/domain/models/models_test.dart` (round-trip con aiProviderId)
- Test: `test/features/settings/settings_page_test.dart` (selezione provider + consenso)

**Interfaces:**
- Produces:
  - `UserProfile.aiProviderId` (String, default `'on_device'`) — in costruttore (con default), `guest()`, `toJson`, `fromJson` (default `'on_device'` se assente), `copyWith`.
  - In `SettingsPage`: sezione "Assistente AI" con due opzioni (`RadioListTile`/`SegmentedButton`): **On-device (consigliato)** e **Usa la mia chiave (BYO)**; selezionando BYO compare un **avviso di consenso** ("I tuoi messaggi verranno inviati al provider cloud scelto — fuori dal tuo dispositivo"). La scelta è persistita in `profile.aiProviderId`.

> Nota: l'input effettivo della chiave API, la chiamata cloud reale e il cablaggio di Gemma on-device restano DEFERITI dietro `AIProvider` (oggi `EchoAIProvider`). Questo task persiste la preferenza e mostra il consenso.

- [ ] **Step 1: Scrivi i test (falliscono)**

In `test/domain/models/models_test.dart` aggiungi:
```dart
  test('UserProfile aiProviderId default on_device + round-trip', () {
    final p = UserProfile.guest();
    expect(p.aiProviderId, 'on_device');
    final c = p.copyWith(aiProviderId: 'byo_key');
    expect(UserProfile.fromJson(c.toJson()).aiProviderId, 'byo_key');
  });

  test('UserProfile.fromJson defaulta aiProviderId se assente', () {
    final legacy = UserProfile.guest().toJson()..remove('aiProviderId');
    expect(UserProfile.fromJson(legacy).aiProviderId, 'on_device');
  });
```

In `test/features/settings/settings_page_test.dart` aggiungi un test: selezionando "Usa la mia chiave (BYO)" compare l'avviso di consenso e la preferenza viene salvata (`profileRepositoryProvider` → `aiProviderId == 'byo_key'`), dentro `tester.runAsync`.

- [ ] **Step 2: Esegui (FALLISCONO)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/domain/models/models_test.dart test/features/settings/settings_page_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

In `lib/domain/models/user_profile.dart`: aggiungi il campo `final String aiProviderId;` con default `'on_device'` nel costruttore; includilo in `guest()` (default), `toJson()` (`'aiProviderId': aiProviderId`), `fromJson()` (`aiProviderId: j['aiProviderId'] as String? ?? 'on_device'`), e in `copyWith({String? aiProviderId, ...})`.

In `lib/features/settings/settings_page.dart`: aggiungi una sezione "Assistente AI" con due opzioni; al cambio, salva `profile.copyWith(aiProviderId: ...)` via `profileRepositoryProvider` e aggiorna lo stato; se la scelta è `byo_key`, mostra un testo di consenso (es. Card/Text con l'avviso privacy).

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`, tutti verdi; analyze pulito.

- [ ] **Step 5: Commit**

```bash
git add lib/domain/models/user_profile.dart lib/features/settings/settings_page.dart test/domain/models/models_test.dart test/features/settings/settings_page_test.dart
git commit -m "feat: preferenza provider AI (on-device/BYO-key opt-in con consenso)"
```

---

## Verifica finale del piano

- [ ] `export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo EXIT=$?` → `EXIT=0`, tutti verdi.
- [ ] `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura spec:** ✅ Info sul Progetto (Task 1), export+delete dati/privacy (Task 2), pannello Impostazioni + profilo + notifiche + accesso da icona Profilo (Task 3), preferenza provider AI con consenso BYO-key (Task 4). **Deferito (documentato):** input chiave API + chiamata cloud reale + cablaggio Gemma on-device (dietro `AIProvider`, con il backlog sicurezza del Piano 06); export "verso file"/condivisione nativa (qui l'export produce il JSON, la condivisione `share`/salvataggio file è un follow-up di piattaforma).

**Scan placeholder:** ✅ nessun TBD nel codice di produzione; le parti "a discrezione dell'implementer" (corpo SettingsPage) hanno interfacce e comportamenti vincolati dai test; note sui ripple e sull'esempio `harness()` da rimuovere esplicite.

**Coerenza tipi:** ✅ `clear()` sui tre repository, `DataPortabilityService`/`dataPortabilityProvider`, `InfoPage`, `SettingsPage`, `UserProfile.aiProviderId` coerenti tra definizione e uso. Pushed route con Scaffold proprio (corretto, non sono tab). Test con Hive dentro `tester.runAsync`.
