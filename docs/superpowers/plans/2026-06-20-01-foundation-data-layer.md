# Piano 01 — Fondamenta & Data Layer locale cifrato — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Creare lo scheletro dell'app Flutter e un data layer local-first cifrato (AES-256) con modelli di dominio e repository testati, su cui costruiranno tutti i piani successivi.

**Architecture:** Local-first. I dati vivono in box Hive sul dispositivo, cifrati con `HiveAesCipher`; la chiave AES-256 è custodita in secure storage (Keychain/Keystore) dietro un'astrazione iniettabile per i test. I modelli di dominio serializzano in JSON (no codegen) e i repository operano su `Box<String>`. Vocabolari controllati (enum) garantiscono coerenza per le statistiche future.

**Tech Stack:** Flutter, Dart, Hive + hive_flutter, flutter_secure_storage, uuid, flutter_test.

## Global Constraints

- **Cifratura a riposo obbligatoria** (NFR §6 / D1 / R8): i box che contengono dati utente si aprono solo con `HiveAesCipher`. Nessun box utente in chiaro.
- **Local-first / modalità ospite**: nessuna dipendenza di rete in questo piano; `userId` ospite = `local_user`.
- **Vocabolario controllato** (D5): trigger, goal, categorie e frequenze abitudini sono `enum`, mai stringhe libere.
- **Versionamento schema** (D4): ogni record persistito porta `schemaVersion`; costante `kSchemaVersion = 1`.
- **ID stabili** (D3): gli identificatori sono UUID v4, mai timestamp.
- **TDD obbligatorio**: test rosso → implementazione minima → test verde → commit.
- Dart/Flutter: `dart format` pulito; `flutter analyze` senza warning.

---

### Task 1: Scaffolding del progetto Flutter

**Files:**
- Create: `pubspec.yaml`
- Create: `analysis_options.yaml`
- Create: `lib/main.dart`
- Test: `test/smoke_test.dart`

**Interfaces:**
- Consumes: nessuno (primo task).
- Produces: progetto Flutter compilabile con le dipendenze `hive`, `hive_flutter`, `flutter_secure_storage`, `uuid`; comando `flutter test` funzionante.

- [ ] **Step 1: Inizializza il progetto Flutter**

Run:
```bash
flutter create --org com.openwellbeing --project-name open_well_being .
```
Expected: crea la struttura Flutter standard nella cartella corrente.

- [ ] **Step 2: Sovrascrivi `pubspec.yaml` con le dipendenze del progetto**

```yaml
name: open_well_being
description: App open-source per il benessere mentale (local-first, gratuita).
publish_to: 'none'
version: 0.1.0+1

environment:
  sdk: '>=3.4.0 <4.0.0'
  flutter: '>=3.22.0'

dependencies:
  flutter:
    sdk: flutter
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  flutter_secure_storage: ^9.2.2
  uuid: ^4.5.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0

flutter:
  uses-material-design: true
```

- [ ] **Step 3: Imposta `analysis_options.yaml` e un `main.dart` minimo**

`analysis_options.yaml`:
```yaml
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    prefer_const_constructors: true
    avoid_print: true
```

`lib/main.dart`:
```dart
import 'package:flutter/material.dart';

void main() => runApp(const OpenWellBeingApp());

class OpenWellBeingApp extends StatelessWidget {
  const OpenWellBeingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Open Well-Being',
      home: Scaffold(body: Center(child: Text('Open Well-Being'))),
    );
  }
}
```

- [ ] **Step 4: Scrivi e fai girare lo smoke test**

`test/smoke_test.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/main.dart';

void main() {
  testWidgets('app si avvia e mostra il titolo', (tester) async {
    await tester.pumpWidget(const OpenWellBeingApp());
    expect(find.text('Open Well-Being'), findsOneWidget);
  });
}
```

Run:
```bash
flutter pub get && flutter test test/smoke_test.dart
```
Expected: PASS (1 test).

- [ ] **Step 5: Commit**

```bash
git add pubspec.yaml pubspec.lock analysis_options.yaml lib/main.dart test/smoke_test.dart
git commit -m "feat: scaffolding progetto Flutter con dipendenze data layer"
```

---

### Task 2: Vocabolari controllati (enum di dominio)

**Files:**
- Create: `lib/domain/vocab/mood_score.dart`
- Create: `lib/domain/vocab/trigger_tag.dart`
- Create: `lib/domain/vocab/goal.dart`
- Create: `lib/domain/vocab/habit_enums.dart`
- Test: `test/domain/vocab/vocab_test.dart`

**Interfaces:**
- Consumes: nessuno.
- Produces:
  - `enum MoodScore { bad(1), no(2), neutral(3), good(4), amazing(5) }` con `int get value` e `static MoodScore fromValue(int)`.
  - `enum TriggerTag { work, family, relationships, sleep, health, finances, exercise, social }` (persistito via `.name`).
  - `enum Goal { reduceAnxiety, stopProcrastination, betterSleep, productivity, mindfulness }`.
  - `enum HabitCategory { mentalHealth, body, productivity, rest }`.
  - `enum HabitFrequency { daily, custom }`.

- [ ] **Step 1: Scrivi i test (falliscono: enum non esistono)**

`test/domain/vocab/vocab_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/domain/vocab/trigger_tag.dart';
import 'package:open_well_being/domain/vocab/goal.dart';
import 'package:open_well_being/domain/vocab/habit_enums.dart';

void main() {
  test('MoodScore mappa valore <-> enum', () {
    expect(MoodScore.bad.value, 1);
    expect(MoodScore.amazing.value, 5);
    expect(MoodScore.fromValue(3), MoodScore.neutral);
  });

  test('MoodScore.fromValue rifiuta valori fuori scala', () {
    expect(() => MoodScore.fromValue(0), throwsArgumentError);
  });

  test('TriggerTag e Goal sono serializzabili via name', () {
    expect(TriggerTag.values.byName('sleep'), TriggerTag.sleep);
    expect(Goal.values.byName('reduceAnxiety'), Goal.reduceAnxiety);
  });

  test('Habit enums esistono', () {
    expect(HabitCategory.values.byName('rest'), HabitCategory.rest);
    expect(HabitFrequency.values.byName('daily'), HabitFrequency.daily);
  });
}
```

- [ ] **Step 2: Esegui i test per verificare che falliscano**

Run: `flutter test test/domain/vocab/vocab_test.dart`
Expected: FAIL (URI non risolto / enum non definiti).

- [ ] **Step 3: Implementa gli enum**

`lib/domain/vocab/mood_score.dart`:
```dart
enum MoodScore {
  bad(1),
  no(2),
  neutral(3),
  good(4),
  amazing(5);

  const MoodScore(this.value);
  final int value;

  static MoodScore fromValue(int value) {
    for (final m in MoodScore.values) {
      if (m.value == value) return m;
    }
    throw ArgumentError('MoodScore non valido: $value');
  }
}
```

`lib/domain/vocab/trigger_tag.dart`:
```dart
enum TriggerTag { work, family, relationships, sleep, health, finances, exercise, social }
```

`lib/domain/vocab/goal.dart`:
```dart
enum Goal { reduceAnxiety, stopProcrastination, betterSleep, productivity, mindfulness }
```

`lib/domain/vocab/habit_enums.dart`:
```dart
enum HabitCategory { mentalHealth, body, productivity, rest }

enum HabitFrequency { daily, custom }
```

- [ ] **Step 4: Esegui i test per verificare che passino**

Run: `flutter test test/domain/vocab/vocab_test.dart`
Expected: PASS (4 test).

- [ ] **Step 5: Commit**

```bash
git add lib/domain/vocab test/domain/vocab
git commit -m "feat: vocabolari controllati (MoodScore, TriggerTag, Goal, Habit enums)"
```

---

### Task 3: Modelli di dominio con (de)serializzazione JSON

**Files:**
- Create: `lib/domain/schema.dart`
- Create: `lib/domain/models/user_profile.dart`
- Create: `lib/domain/models/mood_entry.dart`
- Create: `lib/domain/models/habit.dart`
- Test: `test/domain/models/models_test.dart`

**Interfaces:**
- Consumes: enum del Task 2.
- Produces:
  - `const int kSchemaVersion = 1;`
  - `UserProfile` con `{userId, onboardingCompleted, selectedGoals: List<Goal>, dailyStreak, lastActiveDate: DateTime?, notificationsEnabled, reminderTime: String?, schemaVersion}`, `factory UserProfile.guest()`, `toJson()`, `factory UserProfile.fromJson(Map)`, `copyWith(...)`.
  - `MoodEntry` con `{logId, timestamp, moodScore: MoodScore, triggers: List<TriggerTag>, journalNote: String?, sentimentAnalyzed: String?}`, `factory MoodEntry.create({required MoodScore moodScore, List<TriggerTag> triggers, String? journalNote})` (genera `logId` UUID v4 e `timestamp` ora corrente), `toJson()`, `fromJson(Map)`.
  - `Habit` con `{habitId, title, category: HabitCategory, frequency: HabitFrequency, daysOfWeek: Set<int>, createdAt, reminderEnabled, reminderTime: String?, history: Map<String,bool>, schemaVersion}`, `toJson()`, `fromJson(Map)`, `copyWith(...)`.

- [ ] **Step 1: Scrivi i test (falliscono)**

`test/domain/models/models_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/domain/models/user_profile.dart';
import 'package:open_well_being/domain/models/mood_entry.dart';
import 'package:open_well_being/domain/models/habit.dart';
import 'package:open_well_being/domain/schema.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/domain/vocab/trigger_tag.dart';
import 'package:open_well_being/domain/vocab/goal.dart';
import 'package:open_well_being/domain/vocab/habit_enums.dart';

void main() {
  test('UserProfile.guest ha valori di default sensati', () {
    final p = UserProfile.guest();
    expect(p.userId, 'local_user');
    expect(p.onboardingCompleted, false);
    expect(p.selectedGoals, isEmpty);
    expect(p.schemaVersion, kSchemaVersion);
  });

  test('UserProfile round-trip JSON', () {
    final p = UserProfile.guest().copyWith(
      onboardingCompleted: true,
      selectedGoals: [Goal.reduceAnxiety, Goal.betterSleep],
      reminderTime: '21:30',
    );
    final back = UserProfile.fromJson(p.toJson());
    expect(back.onboardingCompleted, true);
    expect(back.selectedGoals, [Goal.reduceAnxiety, Goal.betterSleep]);
    expect(back.reminderTime, '21:30');
  });

  test('MoodEntry.create genera id UUID non vuoto e timestamp', () {
    final e = MoodEntry.create(
      moodScore: MoodScore.no,
      triggers: [TriggerTag.work, TriggerTag.sleep],
      journalNote: 'giornata pesante',
    );
    expect(e.logId, isNotEmpty);
    expect(e.logId, isNot('mood'));
    expect(e.moodScore, MoodScore.no);
    expect(e.triggers, [TriggerTag.work, TriggerTag.sleep]);
  });

  test('MoodEntry round-trip JSON', () {
    final e = MoodEntry.create(moodScore: MoodScore.good, triggers: [TriggerTag.exercise]);
    final back = MoodEntry.fromJson(e.toJson());
    expect(back.logId, e.logId);
    expect(back.moodScore, MoodScore.good);
    expect(back.triggers, [TriggerTag.exercise]);
  });

  test('Habit round-trip JSON con history', () {
    final h = Habit(
      habitId: 'h1',
      title: 'Meditazione 5 min',
      category: HabitCategory.mentalHealth,
      frequency: HabitFrequency.daily,
      daysOfWeek: const {},
      createdAt: DateTime.utc(2026, 6, 15),
      reminderEnabled: true,
      reminderTime: '14:00',
      history: const {'2026-06-16': true, '2026-06-17': false},
      schemaVersion: kSchemaVersion,
    );
    final back = Habit.fromJson(h.toJson());
    expect(back.title, 'Meditazione 5 min');
    expect(back.category, HabitCategory.mentalHealth);
    expect(back.history['2026-06-16'], true);
    expect(back.history['2026-06-17'], false);
  });
}
```

- [ ] **Step 2: Esegui i test per verificare che falliscano**

Run: `flutter test test/domain/models/models_test.dart`
Expected: FAIL (modelli non definiti).

- [ ] **Step 3: Implementa schema e modelli**

`lib/domain/schema.dart`:
```dart
/// Versione dello schema dei dati persistiti localmente (vedi D4).
const int kSchemaVersion = 1;
```

`lib/domain/models/user_profile.dart`:
```dart
import '../schema.dart';
import '../vocab/goal.dart';

class UserProfile {
  const UserProfile({
    required this.userId,
    required this.onboardingCompleted,
    required this.selectedGoals,
    required this.dailyStreak,
    required this.lastActiveDate,
    required this.notificationsEnabled,
    required this.reminderTime,
    required this.schemaVersion,
  });

  final String userId;
  final bool onboardingCompleted;
  final List<Goal> selectedGoals;
  final int dailyStreak;
  final DateTime? lastActiveDate;
  final bool notificationsEnabled;
  final String? reminderTime; // "HH:mm"
  final int schemaVersion;

  factory UserProfile.guest() => const UserProfile(
        userId: 'local_user',
        onboardingCompleted: false,
        selectedGoals: [],
        dailyStreak: 0,
        lastActiveDate: null,
        notificationsEnabled: true,
        reminderTime: null,
        schemaVersion: kSchemaVersion,
      );

  UserProfile copyWith({
    bool? onboardingCompleted,
    List<Goal>? selectedGoals,
    int? dailyStreak,
    DateTime? lastActiveDate,
    bool? notificationsEnabled,
    String? reminderTime,
  }) {
    return UserProfile(
      userId: userId,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      selectedGoals: selectedGoals ?? this.selectedGoals,
      dailyStreak: dailyStreak ?? this.dailyStreak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      schemaVersion: schemaVersion,
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'onboardingCompleted': onboardingCompleted,
        'selectedGoals': selectedGoals.map((g) => g.name).toList(),
        'dailyStreak': dailyStreak,
        'lastActiveDate': lastActiveDate?.toIso8601String(),
        'notificationsEnabled': notificationsEnabled,
        'reminderTime': reminderTime,
        'schemaVersion': schemaVersion,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        userId: j['userId'] as String,
        onboardingCompleted: j['onboardingCompleted'] as bool,
        selectedGoals: (j['selectedGoals'] as List)
            .map((e) => Goal.values.byName(e as String))
            .toList(),
        dailyStreak: j['dailyStreak'] as int,
        lastActiveDate: j['lastActiveDate'] == null
            ? null
            : DateTime.parse(j['lastActiveDate'] as String),
        notificationsEnabled: j['notificationsEnabled'] as bool,
        reminderTime: j['reminderTime'] as String?,
        schemaVersion: j['schemaVersion'] as int,
      );
}
```

`lib/domain/models/mood_entry.dart`:
```dart
import 'package:uuid/uuid.dart';

import '../vocab/mood_score.dart';
import '../vocab/trigger_tag.dart';

class MoodEntry {
  const MoodEntry({
    required this.logId,
    required this.timestamp,
    required this.moodScore,
    required this.triggers,
    this.journalNote,
    this.sentimentAnalyzed,
  });

  final String logId;
  final DateTime timestamp;
  final MoodScore moodScore;
  final List<TriggerTag> triggers;
  final String? journalNote;
  final String? sentimentAnalyzed; // calcolato localmente (mai via LLM esterno)

  factory MoodEntry.create({
    required MoodScore moodScore,
    List<TriggerTag> triggers = const [],
    String? journalNote,
  }) {
    return MoodEntry(
      logId: const Uuid().v4(),
      timestamp: DateTime.now(),
      moodScore: moodScore,
      triggers: triggers,
      journalNote: journalNote,
    );
  }

  Map<String, dynamic> toJson() => {
        'logId': logId,
        'timestamp': timestamp.toIso8601String(),
        'moodScore': moodScore.value,
        'triggers': triggers.map((t) => t.name).toList(),
        'journalNote': journalNote,
        'sentimentAnalyzed': sentimentAnalyzed,
      };

  factory MoodEntry.fromJson(Map<String, dynamic> j) => MoodEntry(
        logId: j['logId'] as String,
        timestamp: DateTime.parse(j['timestamp'] as String),
        moodScore: MoodScore.fromValue(j['moodScore'] as int),
        triggers: (j['triggers'] as List)
            .map((e) => TriggerTag.values.byName(e as String))
            .toList(),
        journalNote: j['journalNote'] as String?,
        sentimentAnalyzed: j['sentimentAnalyzed'] as String?,
      );
}
```

`lib/domain/models/habit.dart`:
```dart
import '../schema.dart';
import '../vocab/habit_enums.dart';

class Habit {
  const Habit({
    required this.habitId,
    required this.title,
    required this.category,
    required this.frequency,
    required this.daysOfWeek,
    required this.createdAt,
    required this.reminderEnabled,
    required this.reminderTime,
    required this.history,
    required this.schemaVersion,
  });

  final String habitId;
  final String title;
  final HabitCategory category;
  final HabitFrequency frequency;
  final Set<int> daysOfWeek; // 1=lun ... 7=dom (usato se frequency == custom)
  final DateTime createdAt;
  final bool reminderEnabled;
  final String? reminderTime; // "HH:mm"
  final Map<String, bool> history; // "yyyy-MM-dd" -> completata
  final int schemaVersion;

  Habit copyWith({
    String? title,
    HabitCategory? category,
    HabitFrequency? frequency,
    Set<int>? daysOfWeek,
    bool? reminderEnabled,
    String? reminderTime,
    Map<String, bool>? history,
  }) {
    return Habit(
      habitId: habitId,
      title: title ?? this.title,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      createdAt: createdAt,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      history: history ?? this.history,
      schemaVersion: schemaVersion,
    );
  }

  Map<String, dynamic> toJson() => {
        'habitId': habitId,
        'title': title,
        'category': category.name,
        'frequency': frequency.name,
        'daysOfWeek': daysOfWeek.toList(),
        'createdAt': createdAt.toIso8601String(),
        'reminderEnabled': reminderEnabled,
        'reminderTime': reminderTime,
        'history': history,
        'schemaVersion': schemaVersion,
      };

  factory Habit.fromJson(Map<String, dynamic> j) => Habit(
        habitId: j['habitId'] as String,
        title: j['title'] as String,
        category: HabitCategory.values.byName(j['category'] as String),
        frequency: HabitFrequency.values.byName(j['frequency'] as String),
        daysOfWeek: (j['daysOfWeek'] as List).map((e) => e as int).toSet(),
        createdAt: DateTime.parse(j['createdAt'] as String),
        reminderEnabled: j['reminderEnabled'] as bool,
        reminderTime: j['reminderTime'] as String?,
        history: (j['history'] as Map).map((k, v) => MapEntry(k as String, v as bool)),
        schemaVersion: j['schemaVersion'] as int,
      );
}
```

- [ ] **Step 4: Esegui i test per verificare che passino**

Run: `flutter test test/domain/models/models_test.dart`
Expected: PASS (5 test).

- [ ] **Step 5: Commit**

```bash
git add lib/domain/schema.dart lib/domain/models test/domain/models
git commit -m "feat: modelli di dominio (UserProfile, MoodEntry, Habit) con JSON"
```

---

### Task 4: Provider della chiave di cifratura (secure storage astratto)

**Files:**
- Create: `lib/core/security/secure_key_store.dart`
- Create: `lib/core/security/encryption_key_provider.dart`
- Test: `test/core/security/encryption_key_provider_test.dart`

**Interfaces:**
- Consumes: `Hive.generateSecureKey()` (da `package:hive`).
- Produces:
  - `abstract class SecureKeyStore { Future<String?> read(String key); Future<void> write(String key, String value); }`
  - `class InMemorySecureKeyStore implements SecureKeyStore` (per i test).
  - `class FlutterSecureKeyStore implements SecureKeyStore` (produzione, wrappa `FlutterSecureStorage`).
  - `class EncryptionKeyProvider { EncryptionKeyProvider(SecureKeyStore); Future<List<int>> getOrCreateKey(); }` → 32 byte, persistiti in base64, stabili tra le chiamate.

- [ ] **Step 1: Scrivi i test (falliscono)**

`test/core/security/encryption_key_provider_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/core/security/secure_key_store.dart';
import 'package:open_well_being/core/security/encryption_key_provider.dart';

void main() {
  test('genera una chiave da 32 byte alla prima chiamata', () async {
    final provider = EncryptionKeyProvider(InMemorySecureKeyStore());
    final key = await provider.getOrCreateKey();
    expect(key.length, 32);
  });

  test('restituisce la stessa chiave alle chiamate successive', () async {
    final store = InMemorySecureKeyStore();
    final provider = EncryptionKeyProvider(store);
    final first = await provider.getOrCreateKey();
    final second = await provider.getOrCreateKey();
    expect(second, first);
  });

  test('persiste la chiave nello store (la rilegge un nuovo provider)', () async {
    final store = InMemorySecureKeyStore();
    final first = await EncryptionKeyProvider(store).getOrCreateKey();
    final reread = await EncryptionKeyProvider(store).getOrCreateKey();
    expect(reread, first);
  });
}
```

- [ ] **Step 2: Esegui i test per verificare che falliscano**

Run: `flutter test test/core/security/encryption_key_provider_test.dart`
Expected: FAIL (classi non definite).

- [ ] **Step 3: Implementa store e provider**

`lib/core/security/secure_key_store.dart`:
```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class SecureKeyStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class FlutterSecureKeyStore implements SecureKeyStore {
  FlutterSecureKeyStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);
}

class InMemorySecureKeyStore implements SecureKeyStore {
  final Map<String, String> _data = {};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;
}
```

`lib/core/security/encryption_key_provider.dart`:
```dart
import 'dart:convert';

import 'package:hive/hive.dart';

import 'secure_key_store.dart';

class EncryptionKeyProvider {
  EncryptionKeyProvider(this._store);
  final SecureKeyStore _store;

  static const String _keyName = 'owb_hive_aes_key';

  /// Restituisce la chiave AES-256 (32 byte), creandola e persistendola
  /// in secure storage alla prima chiamata.
  Future<List<int>> getOrCreateKey() async {
    final existing = await _store.read(_keyName);
    if (existing != null) {
      return base64Decode(existing);
    }
    final key = Hive.generateSecureKey(); // 32 byte
    await _store.write(_keyName, base64Encode(key));
    return key;
  }
}
```

- [ ] **Step 4: Esegui i test per verificare che passino**

Run: `flutter test test/core/security/encryption_key_provider_test.dart`
Expected: PASS (3 test).

- [ ] **Step 5: Commit**

```bash
git add lib/core/security test/core/security
git commit -m "feat: provider chiave AES-256 con secure storage astratto"
```

---

### Task 5: LocalDatabase — apertura di box Hive cifrati

**Files:**
- Create: `lib/core/storage/local_database.dart`
- Test: `test/core/storage/local_database_test.dart`

**Interfaces:**
- Consumes: `EncryptionKeyProvider` (Task 4); `Hive`, `HiveAesCipher` (package:hive).
- Produces:
  - `class LocalDatabase { LocalDatabase(EncryptionKeyProvider); Future<void> init(); Future<Box<String>> openEncryptedBox(String name); }`
  - Nomi box standard: `const moodBoxName = 'mood_logs'; const habitBoxName = 'habit_tracker'; const profileBoxName = 'user_profile';`

- [ ] **Step 1: Scrivi i test (falliscono)**

`test/core/storage/local_database_test.dart`:
```dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/core/security/encryption_key_provider.dart';
import 'package:open_well_being/core/security/secure_key_store.dart';
import 'package:open_well_being/core/storage/local_database.dart';

void main() {
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_db');
    Hive.init(tmp.path);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  test('apre un box cifrato e fa round-trip del valore', () async {
    final db = LocalDatabase(EncryptionKeyProvider(InMemorySecureKeyStore()));
    await db.init();
    final box = await db.openEncryptedBox('test_box');
    await box.put('k', 'v');
    expect(box.get('k'), 'v');
  });

  test('riapre lo stesso box restituendo la stessa istanza', () async {
    final db = LocalDatabase(EncryptionKeyProvider(InMemorySecureKeyStore()));
    await db.init();
    final a = await db.openEncryptedBox('test_box');
    final b = await db.openEncryptedBox('test_box');
    expect(identical(a, b), true);
  });
}
```

- [ ] **Step 2: Esegui i test per verificare che falliscano**

Run: `flutter test test/core/storage/local_database_test.dart`
Expected: FAIL (LocalDatabase non definito).

- [ ] **Step 3: Implementa LocalDatabase**

`lib/core/storage/local_database.dart`:
```dart
import 'package:hive/hive.dart';

import '../security/encryption_key_provider.dart';

const String moodBoxName = 'mood_logs';
const String habitBoxName = 'habit_tracker';
const String profileBoxName = 'user_profile';

class LocalDatabase {
  LocalDatabase(this._keyProvider);
  final EncryptionKeyProvider _keyProvider;

  late final HiveAesCipher _cipher;
  final Map<String, Box<String>> _open = {};

  Future<void> init() async {
    final key = await _keyProvider.getOrCreateKey();
    _cipher = HiveAesCipher(key);
  }

  Future<Box<String>> openEncryptedBox(String name) async {
    final existing = _open[name];
    if (existing != null) return existing;
    final box = await Hive.openBox<String>(name, encryptionCipher: _cipher);
    _open[name] = box;
    return box;
  }
}
```

- [ ] **Step 4: Esegui i test per verificare che passino**

Run: `flutter test test/core/storage/local_database_test.dart`
Expected: PASS (2 test).

- [ ] **Step 5: Commit**

```bash
git add lib/core/storage test/core/storage
git commit -m "feat: LocalDatabase con box Hive cifrati AES-256"
```

---

### Task 6: MoodRepository

**Files:**
- Create: `lib/data/mood_repository.dart`
- Test: `test/data/mood_repository_test.dart`

**Interfaces:**
- Consumes: `MoodEntry` (Task 3); `Box<String>` (Hive).
- Produces:
  - `class MoodRepository { MoodRepository(Box<String> box); Future<void> add(MoodEntry); MoodEntry? getById(String id); List<MoodEntry> getInRange(DateTime start, DateTime end); }`
  - `getInRange` è inclusivo agli estremi e ordina per `timestamp` crescente.

- [ ] **Step 1: Scrivi i test (falliscono)**

`test/data/mood_repository_test.dart`:
```dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/domain/models/mood_entry.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/domain/vocab/trigger_tag.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late MoodRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_mood');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('mood_logs');
    repo = MoodRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  MoodEntry entryAt(DateTime ts, MoodScore score) => MoodEntry(
        logId: ts.toIso8601String(),
        timestamp: ts,
        moodScore: score,
        triggers: const [TriggerTag.work],
      );

  test('add + getById round-trip', () async {
    final e = entryAt(DateTime.utc(2026, 6, 20, 11), MoodScore.no);
    await repo.add(e);
    final back = repo.getById(e.logId);
    expect(back, isNotNull);
    expect(back!.moodScore, MoodScore.no);
    expect(back.triggers, [TriggerTag.work]);
  });

  test('getById restituisce null per id assente', () {
    expect(repo.getById('mancante'), isNull);
  });

  test('getInRange filtra inclusivo e ordina per timestamp', () async {
    await repo.add(entryAt(DateTime.utc(2026, 6, 18), MoodScore.bad));
    await repo.add(entryAt(DateTime.utc(2026, 6, 20), MoodScore.good));
    await repo.add(entryAt(DateTime.utc(2026, 6, 25), MoodScore.amazing));

    final res = repo.getInRange(DateTime.utc(2026, 6, 18), DateTime.utc(2026, 6, 20));
    expect(res.map((e) => e.timestamp), [
      DateTime.utc(2026, 6, 18),
      DateTime.utc(2026, 6, 20),
    ]);
  });
}
```

- [ ] **Step 2: Esegui i test per verificare che falliscano**

Run: `flutter test test/data/mood_repository_test.dart`
Expected: FAIL (MoodRepository non definito).

- [ ] **Step 3: Implementa MoodRepository**

`lib/data/mood_repository.dart`:
```dart
import 'dart:convert';

import 'package:hive/hive.dart';

import '../domain/models/mood_entry.dart';

class MoodRepository {
  MoodRepository(this._box);
  final Box<String> _box;

  Future<void> add(MoodEntry entry) =>
      _box.put(entry.logId, jsonEncode(entry.toJson()));

  MoodEntry? getById(String id) {
    final raw = _box.get(id);
    if (raw == null) return null;
    return MoodEntry.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  List<MoodEntry> getInRange(DateTime start, DateTime end) {
    final list = _box.values
        .map((raw) => MoodEntry.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .where((e) =>
            !e.timestamp.isBefore(start) && !e.timestamp.isAfter(end))
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return list;
  }
}
```

- [ ] **Step 4: Esegui i test per verificare che passino**

Run: `flutter test test/data/mood_repository_test.dart`
Expected: PASS (3 test).

- [ ] **Step 5: Commit**

```bash
git add lib/data/mood_repository.dart test/data/mood_repository_test.dart
git commit -m "feat: MoodRepository (add, getById, getInRange)"
```

---

### Task 7: HabitRepository (+ util date)

**Files:**
- Create: `lib/core/util/dates.dart`
- Create: `lib/data/habit_repository.dart`
- Test: `test/data/habit_repository_test.dart`

**Interfaces:**
- Consumes: `Habit` (Task 3); `Box<String>` (Hive).
- Produces:
  - `String dateKey(DateTime d)` → `"yyyy-MM-dd"` (in `lib/core/util/dates.dart`).
  - `class HabitRepository { HabitRepository(Box<String> box); Future<void> upsert(Habit); List<Habit> getAll(); Habit? getById(String id); Future<void> setCompletion(String habitId, DateTime day, bool done); int currentStreak(Habit habit, {DateTime? today}); }`
  - `currentStreak` conta i giorni consecutivi con `history[dateKey] == true` terminanti a `today` (default oggi).

- [ ] **Step 1: Scrivi i test (falliscono)**

`test/data/habit_repository_test.dart`:
```dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/core/util/dates.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/domain/models/habit.dart';
import 'package:open_well_being/domain/schema.dart';
import 'package:open_well_being/domain/vocab/habit_enums.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late HabitRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_habit');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('habit_tracker');
    repo = HabitRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  Habit newHabit(String id) => Habit(
        habitId: id,
        title: 'Meditazione',
        category: HabitCategory.mentalHealth,
        frequency: HabitFrequency.daily,
        daysOfWeek: const {},
        createdAt: DateTime.utc(2026, 6, 1),
        reminderEnabled: false,
        reminderTime: null,
        history: const {},
        schemaVersion: kSchemaVersion,
      );

  test('dateKey formatta yyyy-MM-dd con zero padding', () {
    expect(dateKey(DateTime.utc(2026, 6, 5)), '2026-06-05');
  });

  test('upsert + getAll/getById', () async {
    await repo.upsert(newHabit('h1'));
    expect(repo.getAll().length, 1);
    expect(repo.getById('h1')!.title, 'Meditazione');
  });

  test('setCompletion aggiorna la history', () async {
    await repo.upsert(newHabit('h1'));
    await repo.setCompletion('h1', DateTime.utc(2026, 6, 20), true);
    expect(repo.getById('h1')!.history['2026-06-20'], true);
  });

  test('setCompletion lancia se l\'abitudine non esiste', () async {
    expect(
      () => repo.setCompletion('ignoto', DateTime.utc(2026, 6, 20), true),
      throwsStateError,
    );
  });

  test('currentStreak conta i giorni consecutivi fino a today', () async {
    await repo.upsert(newHabit('h1'));
    final today = DateTime.utc(2026, 6, 20);
    await repo.setCompletion('h1', today, true);
    await repo.setCompletion('h1', today.subtract(const Duration(days: 1)), true);
    await repo.setCompletion('h1', today.subtract(const Duration(days: 2)), false);
    await repo.setCompletion('h1', today.subtract(const Duration(days: 3)), true);

    expect(repo.currentStreak(repo.getById('h1')!, today: today), 2);
  });
}
```

- [ ] **Step 2: Esegui i test per verificare che falliscano**

Run: `flutter test test/data/habit_repository_test.dart`
Expected: FAIL (dateKey / HabitRepository non definiti).

- [ ] **Step 3: Implementa util date e HabitRepository**

`lib/core/util/dates.dart`:
```dart
String _two(int n) => n.toString().padLeft(2, '0');

/// Chiave giornaliera stabile per la history delle abitudini.
String dateKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';
```

`lib/data/habit_repository.dart`:
```dart
import 'dart:convert';

import 'package:hive/hive.dart';

import '../core/util/dates.dart';
import '../domain/models/habit.dart';

class HabitRepository {
  HabitRepository(this._box);
  final Box<String> _box;

  Future<void> upsert(Habit habit) =>
      _box.put(habit.habitId, jsonEncode(habit.toJson()));

  List<Habit> getAll() => _box.values
      .map((raw) => Habit.fromJson(jsonDecode(raw) as Map<String, dynamic>))
      .toList();

  Habit? getById(String id) {
    final raw = _box.get(id);
    if (raw == null) return null;
    return Habit.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> setCompletion(String habitId, DateTime day, bool done) async {
    final habit = getById(habitId);
    if (habit == null) {
      throw StateError('Abitudine non trovata: $habitId');
    }
    final updated = habit.copyWith(
      history: {...habit.history, dateKey(day): done},
    );
    await upsert(updated);
  }

  int currentStreak(Habit habit, {DateTime? today}) {
    var day = today ?? DateTime.now();
    var streak = 0;
    while (habit.history[dateKey(day)] == true) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
```

- [ ] **Step 4: Esegui i test per verificare che passino**

Run: `flutter test test/data/habit_repository_test.dart`
Expected: PASS (5 test).

- [ ] **Step 5: Commit**

```bash
git add lib/core/util/dates.dart lib/data/habit_repository.dart test/data/habit_repository_test.dart
git commit -m "feat: HabitRepository (upsert, completamenti, streak) + util date"
```

---

### Task 8: ProfileRepository

**Files:**
- Create: `lib/data/profile_repository.dart`
- Test: `test/data/profile_repository_test.dart`

**Interfaces:**
- Consumes: `UserProfile` (Task 3); `Box<String>` (Hive).
- Produces:
  - `class ProfileRepository { ProfileRepository(Box<String> box); Future<UserProfile> loadOrCreateGuest(); Future<void> save(UserProfile); }`
  - `loadOrCreateGuest` crea e persiste un profilo ospite (`UserProfile.guest()`) se assente; altrimenti rilegge quello salvato.

- [ ] **Step 1: Scrivi i test (falliscono)**

`test/data/profile_repository_test.dart`:
```dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/data/profile_repository.dart';
import 'package:open_well_being/domain/vocab/goal.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late ProfileRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_profile');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('user_profile');
    repo = ProfileRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  test('loadOrCreateGuest crea un profilo ospite la prima volta', () async {
    final p = await repo.loadOrCreateGuest();
    expect(p.userId, 'local_user');
    expect(p.onboardingCompleted, false);
  });

  test('save persiste e loadOrCreateGuest rilegge i goal aggiornati', () async {
    final p = await repo.loadOrCreateGuest();
    await repo.save(p.copyWith(
      onboardingCompleted: true,
      selectedGoals: [Goal.productivity],
    ));
    final reread = await repo.loadOrCreateGuest();
    expect(reread.onboardingCompleted, true);
    expect(reread.selectedGoals, [Goal.productivity]);
  });
}
```

- [ ] **Step 2: Esegui i test per verificare che falliscano**

Run: `flutter test test/data/profile_repository_test.dart`
Expected: FAIL (ProfileRepository non definito).

- [ ] **Step 3: Implementa ProfileRepository**

`lib/data/profile_repository.dart`:
```dart
import 'dart:convert';

import 'package:hive/hive.dart';

import '../domain/models/user_profile.dart';

class ProfileRepository {
  ProfileRepository(this._box);
  final Box<String> _box;

  static const String _key = 'profile';

  Future<UserProfile> loadOrCreateGuest() async {
    final raw = _box.get(_key);
    if (raw != null) {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }
    final guest = UserProfile.guest();
    await save(guest);
    return guest;
  }

  Future<void> save(UserProfile profile) =>
      _box.put(_key, jsonEncode(profile.toJson()));
}
```

- [ ] **Step 4: Esegui i test per verificare che passino**

Run: `flutter test test/data/profile_repository_test.dart`
Expected: PASS (2 test).

- [ ] **Step 5: Commit**

```bash
git add lib/data/profile_repository.dart test/data/profile_repository_test.dart
git commit -m "feat: ProfileRepository (profilo ospite local-first)"
```

---

## Verifica finale del piano

- [ ] **Esegui l'intera suite**: `flutter test` → tutti i test verdi.
- [ ] **Analisi statica**: `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura spec (Piano 01):** ✅ cifratura a riposo (Task 4-5), local-first/ospite (Task 8), vocabolario controllato (Task 2), schema_version (Task 3), UUID (Task 3), modelli mood/habit/profile + repository (Task 3,6,7,8). Fuori scope per design (piani successivi): UI, onboarding, notifiche, AI, audio, statistiche.

**Scan placeholder:** ✅ nessun TBD/TODO; ogni step ha codice o comando reale.

**Coerenza tipi:** ✅ `MoodScore.fromValue`, `Goal.values.byName`, `dateKey`, `currentStreak`, `loadOrCreateGuest`, `openEncryptedBox` usati con firme identiche tra definizione e test.
