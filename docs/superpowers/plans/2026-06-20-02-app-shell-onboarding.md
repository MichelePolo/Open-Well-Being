# Piano 02 — App shell & Onboarding — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Dare all'app uno scheletro navigabile (3 tab + icone header), un design system coerente e un onboarding in 3 passaggi con modalità ospite, sopra il data layer del Piano 01.

**Architecture:** Riverpod per dependency injection e stato. I repository del Piano 01 sono esposti come "slot" provider (default: `UnimplementedError`), popolati dal `main()` reale dopo il bootstrap (Hive + secure storage) e sovrascritti nei widget test con finti in memoria — così la UI è testabile headless. Un `AppRoot` instrada verso Onboarding o AppShell in base a `UserProfile.onboardingCompleted`.

**Tech Stack:** Flutter, flutter_riverpod, Hive (dal Piano 01), flutter_test.

## Global Constraints

- **Navigazione: 3 tab** in bottom nav — **Home · Chat · Libreria**; **Profilo** e **Statistiche** sono icone nell'header (R11, ADR). Non aggiungere un 4° tab.
- **Local-first / ospite**: l'app è pienamente usabile senza account; il profilo ospite ha `userId = 'local_user'`.
- **Design system** (valori esatti, vedi `docs/design/ui-chat-mood-tracker.md` e Home): sfondo crema `#FDFBF7`; accenti terracotta e salvia; testo scuro caldo. Definiti come costanti in `AppColors`.
- **Accessibilità**: rispettare "riduci movimento" dove si usano animazioni; etichette semantiche sulle icone di navigazione.
- **TDD**: test (widget o unit) che fallisce → implementazione minima → verde → commit.
- **Plugin di piattaforma fuori dai test**: i widget test NON inizializzano Hive/secure storage reali; usano override Riverpod con finti. Il bootstrap reale vive solo in `main.dart`.
- Dart/Flutter: `flutter analyze` senza warning sui file scritti.
- Comandi flutter: prefissare sempre `export PATH="$PATH:$HOME/development/flutter/bin"`.

---

### Task 1: Riverpod + provider "slot" dei repository

**Files:**
- Modify: `pubspec.yaml` (aggiungi `flutter_riverpod`)
- Create: `lib/app/providers.dart`
- Test: `test/app/providers_test.dart`

**Interfaces:**
- Consumes: `ProfileRepository`, `MoodRepository`, `HabitRepository` (Piano 01).
- Produces:
  - `final profileRepositoryProvider = Provider<ProfileRepository>(...)` — default lancia `UnimplementedError`.
  - `final moodRepositoryProvider = Provider<MoodRepository>(...)` — idem.
  - `final habitRepositoryProvider = Provider<HabitRepository>(...)` — idem.
  - `final appStartProvider = FutureProvider<bool>(...)` — ritorna `onboardingCompleted` del profilo ospite/caricato.

- [ ] **Step 1: Aggiungi la dipendenza**

In `pubspec.yaml`, sezione `dependencies`, aggiungi sotto `uuid`:
```yaml
  flutter_riverpod: ^2.6.1
```
Poi: `export PATH="$PATH:$HOME/development/flutter/bin"; flutter pub get`

- [ ] **Step 2: Scrivi il test (fallisce)**

`test/app/providers_test.dart`:
```dart
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/profile_repository.dart';

void main() {
  late Directory tmp;
  late Box<String> box;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_providers');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('user_profile');
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  test('profileRepositoryProvider senza override lancia UnimplementedError', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(() => container.read(profileRepositoryProvider), throwsUnimplementedError);
  });

  test('appStartProvider riflette onboardingCompleted del profilo', () async {
    final repo = ProfileRepository(box);
    final saved = (await repo.loadOrCreateGuest()).copyWith(onboardingCompleted: true);
    await repo.save(saved);

    final container = ProviderContainer(overrides: [
      profileRepositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);

    final completed = await container.read(appStartProvider.future);
    expect(completed, true);
  });
}
```

- [ ] **Step 3: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/app/providers_test.dart`
Expected: FAIL (providers non definiti).

- [ ] **Step 4: Implementa**

`lib/app/providers.dart`:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/habit_repository.dart';
import '../data/mood_repository.dart';
import '../data/profile_repository.dart';

/// Slot dei repository: il `main()` reale li sovrascrive dopo aver aperto i box
/// cifrati; i test li sovrascrivono con finti in memoria.
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => throw UnimplementedError('profileRepositoryProvider va sovrascritto'),
);

final moodRepositoryProvider = Provider<MoodRepository>(
  (ref) => throw UnimplementedError('moodRepositoryProvider va sovrascritto'),
);

final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => throw UnimplementedError('habitRepositoryProvider va sovrascritto'),
);

/// True se l'onboarding è già stato completato.
final appStartProvider = FutureProvider<bool>((ref) async {
  final profile = await ref.watch(profileRepositoryProvider).loadOrCreateGuest();
  return profile.onboardingCompleted;
});
```

- [ ] **Step 5: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/app/providers_test.dart && flutter analyze
```
Expected: PASS (2 test), analyze pulito.
```bash
git add pubspec.yaml pubspec.lock lib/app/providers.dart test/app/providers_test.dart
git commit -m "feat: provider Riverpod slot dei repository + appStartProvider"
```

---

### Task 2: Design system (AppColors + tema)

**Files:**
- Create: `lib/core/theme/app_theme.dart`
- Test: `test/core/theme/app_theme_test.dart`

**Interfaces:**
- Produces:
  - `class AppColors { static const cream = Color(0xFFFDFBF7); static const terracotta = Color(0xFFCB785C); static const sage = Color(0xFF8BA888); static const sunsetStart = Color(0xFFF6B89A); static const sunsetEnd = Color(0xFFE98A7D); static const textDark = Color(0xFF3A332E); }`
  - `ThemeData buildAppTheme()` — usa `cream` come `scaffoldBackgroundColor` e uno `ColorScheme` seed terracotta.

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/core/theme/app_theme_test.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/core/theme/app_theme.dart';

void main() {
  test('AppColors espone la palette del design system', () {
    expect(AppColors.cream, const Color(0xFFFDFBF7));
    expect(AppColors.terracotta, const Color(0xFFCB785C));
    expect(AppColors.sage, const Color(0xFF8BA888));
  });

  test('buildAppTheme usa lo sfondo crema ed è material3', () {
    final theme = buildAppTheme();
    expect(theme.scaffoldBackgroundColor, AppColors.cream);
    expect(theme.useMaterial3, true);
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/core/theme/app_theme_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/core/theme/app_theme.dart`:
```dart
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color cream = Color(0xFFFDFBF7);
  static const Color terracotta = Color(0xFFCB785C);
  static const Color sage = Color(0xFF8BA888);
  static const Color sunsetStart = Color(0xFFF6B89A);
  static const Color sunsetEnd = Color(0xFFE98A7D);
  static const Color textDark = Color(0xFF3A332E);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.terracotta,
    primary: AppColors.terracotta,
    secondary: AppColors.sage,
    surface: AppColors.cream,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.cream,
    textTheme: ThemeData.light().textTheme.apply(
          bodyColor: AppColors.textDark,
          displayColor: AppColors.textDark,
        ),
  );
}
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/core/theme/app_theme_test.dart && flutter analyze
```
Expected: PASS (2 test), analyze pulito.
```bash
git add lib/core/theme/app_theme.dart test/core/theme/app_theme_test.dart
git commit -m "feat: design system (AppColors + buildAppTheme)"
```

---

### Task 3: App shell (3 tab + icone header)

**Files:**
- Create: `lib/features/shell/app_shell.dart`
- Create: `lib/features/shell/placeholder_page.dart`
- Test: `test/features/shell/app_shell_test.dart`

**Interfaces:**
- Consumes: `buildAppTheme` (Task 2).
- Produces:
  - `class AppShell extends StatefulWidget` — `Scaffold` con `bottomNavigationBar` a 3 voci (Home/Chat/Libreria) che cambia il body; `AppBar` con due `IconButton` (Profilo a sinistra, Statistiche a destra) con `tooltip`/`Semantics`.
  - `class PlaceholderPage extends StatelessWidget { const PlaceholderPage(this.label, {super.key}); }` — mostra `label` al centro (usata per i contenuti futuri dei tab).

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/features/shell/app_shell_test.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/shell/app_shell.dart';

void main() {
  Widget harness() => const MaterialApp(home: AppShell());

  testWidgets('mostra 3 tab e parte dalla Home', (tester) async {
    await tester.pumpWidget(harness());
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Chat'), findsWidgets);
    expect(find.text('Libreria'), findsWidgets);
    // Body iniziale = Home
    expect(find.text('Home', skipOffstage: false), findsWidgets);
  });

  testWidgets('toccando Libreria cambia il body', (tester) async {
    await tester.pumpWidget(harness());
    await tester.tap(find.text('Libreria'));
    await tester.pumpAndSettle();
    expect(find.text('Contenuto: Libreria'), findsOneWidget);
  });

  testWidgets('header ha le icone Profilo e Statistiche (con tooltip)', (tester) async {
    await tester.pumpWidget(harness());
    expect(find.byTooltip('Profilo'), findsOneWidget);
    expect(find.byTooltip('Statistiche'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/shell/app_shell_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/shell/placeholder_page.dart`:
```dart
import 'package:flutter/material.dart';

class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Contenuto: $label'));
  }
}
```

`lib/features/shell/app_shell.dart`:
```dart
import 'package:flutter/material.dart';

import 'placeholder_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _labels = ['Home', 'Chat', 'Libreria'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.person_outline),
          tooltip: 'Profilo',
          onPressed: () {},
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.insights_outlined),
            tooltip: 'Statistiche',
            onPressed: () {},
          ),
        ],
        title: Text(_labels[_index]),
      ),
      body: PlaceholderPage(_labels[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Libreria'),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/shell/app_shell_test.dart && flutter analyze
```
Expected: PASS (3 test), analyze pulito.
```bash
git add lib/features/shell test/features/shell
git commit -m "feat: app shell con 3 tab e icone header (Profilo/Statistiche)"
```

---

### Task 4: Onboarding (3 passaggi) + routing gate + wiring main

**Files:**
- Create: `lib/features/onboarding/onboarding_flow.dart`
- Create: `lib/app/app_root.dart`
- Modify: `lib/main.dart`
- Test: `test/features/onboarding/onboarding_flow_test.dart`
- Test: `test/app/app_root_test.dart`

**Interfaces:**
- Consumes: `profileRepositoryProvider`, `appStartProvider` (Task 1); `AppShell` (Task 3); `Goal` (Piano 01).
- Produces:
  - `class OnboardingFlow extends ConsumerStatefulWidget` — 3 schermate: Benvenuto → Scelta obiettivi (chips multi-selezione su `Goal`) → Account opzionale ("Continua come ospite"). Al termine salva il profilo (`onboardingCompleted: true`, `selectedGoals`) via `profileRepositoryProvider` e invalida `appStartProvider`.
  - `class AppRoot extends ConsumerWidget` — osserva `appStartProvider`: loading → indicatore; `false` → `OnboardingFlow`; `true` → `AppShell`.

- [ ] **Step 1: Scrivi i test (falliscono)**

`test/features/onboarding/onboarding_flow_test.dart`:
```dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/profile_repository.dart';
import 'package:open_well_being/features/onboarding/onboarding_flow.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late ProfileRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_onb');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('user_profile');
    repo = ProfileRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  testWidgets('completa l\'onboarding salva il profilo come ospite', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [profileRepositoryProvider.overrideWithValue(repo)],
      child: const MaterialApp(home: OnboardingFlow()),
    ));

    // Step 1: Benvenuto -> Inizia
    await tester.tap(find.text('Inizia'));
    await tester.pumpAndSettle();

    // Step 2: scegli un obiettivo -> Continua
    await tester.tap(find.text('Ansia'));
    await tester.tap(find.text('Continua'));
    await tester.pumpAndSettle();

    // Step 3: Continua come ospite
    await tester.tap(find.text('Continua come ospite'));
    await tester.pumpAndSettle();

    final profile = await repo.loadOrCreateGuest();
    expect(profile.onboardingCompleted, true);
    expect(profile.userId, 'local_user');
    expect(profile.selectedGoals, isNotEmpty);
  });
}
```

`test/app/app_root_test.dart`:
```dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/app_root.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/profile_repository.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late ProfileRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_root');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('user_profile');
    repo = ProfileRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  testWidgets('profilo nuovo (onboarding non fatto) -> mostra Onboarding', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [profileRepositoryProvider.overrideWithValue(repo)],
      child: const MaterialApp(home: AppRoot()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Inizia'), findsOneWidget); // schermata di benvenuto
  });

  testWidgets('onboarding completato -> mostra AppShell', (tester) async {
    final p = (await repo.loadOrCreateGuest()).copyWith(onboardingCompleted: true);
    await repo.save(p);

    await tester.pumpWidget(ProviderScope(
      overrides: [profileRepositoryProvider.overrideWithValue(repo)],
      child: const MaterialApp(home: AppRoot()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Libreria'), findsWidgets); // bottom nav dell'AppShell
  });
}
```

- [ ] **Step 2: Esegui (FALLISCONO)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/onboarding/onboarding_flow_test.dart test/app/app_root_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa onboarding, app_root e wiring**

`lib/features/onboarding/onboarding_flow.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/vocab/goal.dart';

class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  int _step = 0;
  final Set<Goal> _selected = {};

  static const Map<Goal, String> _goalLabels = {
    Goal.reduceAnxiety: 'Ansia',
    Goal.stopProcrastination: 'Procrastinazione',
    Goal.betterSleep: 'Sonno',
    Goal.productivity: 'Produttività',
    Goal.mindfulness: 'Consapevolezza',
  };

  Future<void> _finish() async {
    final repo = ref.read(profileRepositoryProvider);
    final current = await repo.loadOrCreateGuest();
    await repo.save(current.copyWith(
      onboardingCompleted: true,
      selectedGoals: _selected.toList(),
    ));
    ref.invalidate(appStartProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: switch (_step) {
            0 => _Welcome(onNext: () => setState(() => _step = 1)),
            1 => _Goals(
                labels: _goalLabels,
                selected: _selected,
                onToggle: (g) => setState(
                  () => _selected.contains(g) ? _selected.remove(g) : _selected.add(g),
                ),
                onNext: () => setState(() => _step = 2),
              ),
            _ => _Account(onGuest: _finish),
          },
        ),
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.onNext});
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Open Well-Being', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        const Text("Un'app per te, gratis al 100% e privata."),
        const Spacer(),
        FilledButton(onPressed: onNext, child: const Text('Inizia')),
      ],
    );
  }
}

class _Goals extends StatelessWidget {
  const _Goals({
    required this.labels,
    required this.selected,
    required this.onToggle,
    required this.onNext,
  });
  final Map<Goal, String> labels;
  final Set<Goal> selected;
  final ValueChanged<Goal> onToggle;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text('Su cosa vuoi lavorare?', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            for (final entry in labels.entries)
              FilterChip(
                label: Text(entry.value),
                selected: selected.contains(entry.key),
                onSelected: (_) => onToggle(entry.key),
              ),
          ],
        ),
        const Spacer(),
        FilledButton(onPressed: onNext, child: const Text('Continua')),
      ],
    );
  }
}

class _Account extends StatelessWidget {
  const _Account({required this.onGuest});
  final VoidCallback onGuest;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Vuoi sincronizzare?', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        const Text('Puoi creare un account più tardi. I tuoi dati restano sul telefono.'),
        const Spacer(),
        FilledButton(onPressed: onGuest, child: const Text('Continua come ospite')),
      ],
    );
  }
}
```

`lib/app/app_root.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/onboarding/onboarding_flow.dart';
import '../features/shell/app_shell.dart';
import 'providers.dart';

class AppRoot extends ConsumerWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final start = ref.watch(appStartProvider);
    return start.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Errore: $e'))),
      data: (completed) => completed ? const AppShell() : const OnboardingFlow(),
    );
  }
}
```

`lib/main.dart` (sostituisci interamente — il bootstrap reale apre i box cifrati e popola gli slot; non è coperto da widget test perché usa plugin di piattaforma):
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app_root.dart';
import 'app/providers.dart';
import 'core/security/encryption_key_provider.dart';
import 'core/security/secure_key_store.dart';
import 'core/storage/local_database.dart';
import 'core/theme/app_theme.dart';
import 'data/habit_repository.dart';
import 'data/mood_repository.dart';
import 'data/profile_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final db = LocalDatabase(EncryptionKeyProvider(FlutterSecureKeyStore()));
  await db.init();
  final profileBox = await db.openEncryptedBox(profileBoxName);
  final moodBox = await db.openEncryptedBox(moodBoxName);
  final habitBox = await db.openEncryptedBox(habitBoxName);

  runApp(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(ProfileRepository(profileBox)),
        moodRepositoryProvider.overrideWithValue(MoodRepository(moodBox)),
        habitRepositoryProvider.overrideWithValue(HabitRepository(habitBox)),
      ],
      child: const OpenWellBeingApp(),
    ),
  );
}

class OpenWellBeingApp extends StatelessWidget {
  const OpenWellBeingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Open Well-Being',
      theme: buildAppTheme(),
      home: const AppRoot(),
    );
  }
}
```

> **Nota:** lo smoke test del Piano 01 (`test/smoke_test.dart`) costruiva `OpenWellBeingApp` senza `ProviderScope` e si aspettava il testo "Open Well-Being". Ora `OpenWellBeingApp` contiene `AppRoot`, che richiede un `ProviderScope` con `profileRepositoryProvider` sovrascritto. **Aggiorna `test/smoke_test.dart`** per avvolgere in un `ProviderScope` con override (usa un box Hive temporaneo come negli altri test) e verificare che l'app costruisca senza eccezioni (es. trova un `MaterialApp`). Mantieni un solo test verde e coerente.

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test && flutter analyze
```
Expected: tutti verdi (inclusi i nuovi onboarding/app_root e lo smoke aggiornato), analyze pulito.

- [ ] **Step 5: Commit**

```bash
git add lib/features/onboarding lib/app/app_root.dart lib/main.dart test/features/onboarding test/app/app_root_test.dart test/smoke_test.dart
git commit -m "feat: onboarding 3 passaggi + routing AppRoot + wiring main"
```

---

## Verifica finale del piano

- [ ] `export PATH="$PATH:$HOME/development/flutter/bin"; flutter test` → tutti verdi.
- [ ] `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura spec:** ✅ navigazione 3 tab + icone header (Task 3, R11); onboarding 3 passaggi + ospite (Task 4); design system valori esatti (Task 2); local-first/ospite (Task 1,4); DI Riverpod (Task 1). Fuori scope (piani successivi): contenuti reali dei tab (mood, chat, libreria, statistiche).

**Scan placeholder:** ✅ nessun TBD; ogni step ha codice/comandi reali. La nota sullo smoke test è risolta esplicitamente nel Task 4 Step 3.

**Coerenza tipi:** ✅ `profileRepositoryProvider`/`appStartProvider` definiti in Task 1 e usati identici in Task 4; `AppShell`/`OnboardingFlow`/`AppRoot`/`buildAppTheme` con firme coerenti tra definizione e uso.
