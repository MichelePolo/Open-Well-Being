# Piano 09 — Soundscapes (audio) — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Aggiungere i soundscapes alla Libreria: catalogo dei suoni, un motore di riproduzione dietro astrazione (stato reattivo), e la UI (lista suoni + mini-player) nel tab Libreria con selettore Articoli/Suoni.

**Architecture:** L'audio reale è dietro l'interfaccia `AudioBackend` (default `SilentAudioBackend` no-op); un `PlaybackController` (Riverpod `Notifier<PlaybackState>`) gestisce lo stato della riproduzione e delega al backend. La UI osserva lo stato. Il backend reale (`just_audio`/`audio_service`), i file audio CC0 e i controlli da lock-screen sono DEFERITI al wiring, confinati dietro l'interfaccia.

**Tech Stack:** Flutter, flutter_riverpod (Notifier), flutter_test.

## Global Constraints

- **Audio reale deferito**: nessuna dipendenza `just_audio`/`audio_service` aggiunta in questo piano; il default `SilentAudioBackend` non emette suono (la UI riflette comunque lo stato). I file CC0 e il backend reale sono un follow-up (con relative voci `assets:` in pubspec).
- **Pagine-tab senza Scaffold** (lezione Piani 07/08): la UI dei suoni vive dentro `LibraryPage` (che è già una pagina-tab senza Scaffold proprio). Nessun secondo Scaffold/AppBar.
- **Reattività**: la lista e il mini-player osservano `playbackControllerProvider`; premere play/pause aggiorna lo stato e quindi la UI.
- **NON modificare `lib/data`/`lib/domain`** (questo piano vive in `lib/features/soundscapes` + integrazione `LibraryPage`).
- TDD; `flutter analyze` pulito. Comandi flutter: prefissare `export PATH="$PATH:$HOME/development/flutter/bin"`. Suite intera con `timeout 420`.

---

### Task 1: Catalogo soundscapes

**Files:**
- Create: `lib/features/soundscapes/soundscape_track.dart`
- Create: `lib/features/soundscapes/soundscape_catalog.dart`
- Test: `test/features/soundscapes/soundscape_catalog_test.dart`

**Interfaces:**
- Produces:
  - `enum SoundscapeCategory { sleep, focus, meditation }` + `const Map<SoundscapeCategory,String> soundscapeCategoryLabels` (Sonno/Focus/Meditazione).
  - `class SoundscapeTrack { const SoundscapeTrack({required this.id, required this.title, required this.category, required this.minutes, required this.asset}); final String id, title, asset; final SoundscapeCategory category; final int minutes; }`
  - `const List<SoundscapeTrack> soundscapeCatalog` (≥3, ogni categoria coperta, id univoci, `asset` = path placeholder es. `assets/audio/<id>.ogg`, file da aggiungere col backend reale).
  - `List<SoundscapeTrack> soundscapes({SoundscapeCategory? category})`.

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/features/soundscapes/soundscape_catalog_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/soundscapes/soundscape_track.dart';
import 'package:open_well_being/features/soundscapes/soundscape_catalog.dart';

void main() {
  test('catalogo non vuoto, tutte le categorie, id univoci, durata positiva', () {
    expect(soundscapeCatalog, isNotEmpty);
    for (final c in SoundscapeCategory.values) {
      expect(soundscapes(category: c), isNotEmpty, reason: 'manca $c');
    }
    final ids = soundscapeCatalog.map((t) => t.id).toSet();
    expect(ids.length, soundscapeCatalog.length);
    expect(soundscapeCatalog.every((t) => t.minutes > 0 && t.asset.isNotEmpty), true);
  });

  test('soundscapes filtra per categoria', () {
    final focus = soundscapes(category: SoundscapeCategory.focus);
    expect(focus.every((t) => t.category == SoundscapeCategory.focus), true);
    expect(soundscapes().length, soundscapeCatalog.length);
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/soundscapes/soundscape_catalog_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/soundscapes/soundscape_track.dart`:
```dart
enum SoundscapeCategory { sleep, focus, meditation }

const Map<SoundscapeCategory, String> soundscapeCategoryLabels = {
  SoundscapeCategory.sleep: 'Sonno',
  SoundscapeCategory.focus: 'Focus',
  SoundscapeCategory.meditation: 'Meditazione',
};

class SoundscapeTrack {
  const SoundscapeTrack({
    required this.id,
    required this.title,
    required this.category,
    required this.minutes,
    required this.asset,
  });

  final String id;
  final String title;
  final SoundscapeCategory category;
  final int minutes;
  final String asset;
}
```

`lib/features/soundscapes/soundscape_catalog.dart`:
```dart
import 'soundscape_track.dart';

/// Catalogo dei soundscapes. Gli `asset` sono path placeholder: i file audio
/// CC0 e il backend reale (just_audio/audio_service) sono un follow-up.
const List<SoundscapeTrack> soundscapeCatalog = [
  SoundscapeTrack(
    id: 'pioggia',
    title: 'Pioggia d\'autunno',
    category: SoundscapeCategory.sleep,
    minutes: 30,
    asset: 'assets/audio/pioggia.ogg',
  ),
  SoundscapeTrack(
    id: 'onde-focus',
    title: 'Onde per il focus',
    category: SoundscapeCategory.focus,
    minutes: 20,
    asset: 'assets/audio/onde-focus.ogg',
  ),
  SoundscapeTrack(
    id: 'respiro-guidato',
    title: 'Respiro guidato',
    category: SoundscapeCategory.meditation,
    minutes: 10,
    asset: 'assets/audio/respiro-guidato.ogg',
  ),
];

List<SoundscapeTrack> soundscapes({SoundscapeCategory? category}) {
  if (category == null) return soundscapeCatalog;
  return soundscapeCatalog.where((t) => t.category == category).toList();
}
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/soundscapes/soundscape_catalog_test.dart && flutter analyze
```
Expected: PASS (2 test), analyze pulito.
```bash
git add lib/features/soundscapes/soundscape_track.dart lib/features/soundscapes/soundscape_catalog.dart test/features/soundscapes/soundscape_catalog_test.dart
git commit -m "feat: catalogo soundscapes (modello + contenuti + filtro)"
```

---

### Task 2: AudioBackend + PlaybackController (stato riproduzione)

**Files:**
- Create: `lib/features/soundscapes/audio_backend.dart`
- Create: `lib/features/soundscapes/playback_controller.dart`
- Test: `test/features/soundscapes/playback_controller_test.dart`

**Interfaces:**
- Produces:
  - `abstract class AudioBackend { Future<void> play(String source); Future<void> pause(); Future<void> stop(); }`
  - `class SilentAudioBackend implements AudioBackend` (no-op).
  - `class PlaybackState { const PlaybackState({this.track, this.isPlaying = false}); final SoundscapeTrack? track; final bool isPlaying; PlaybackState copyWith({SoundscapeTrack? track, bool? isPlaying}); }`
  - `class PlaybackController extends Notifier<PlaybackState>` con `play(SoundscapeTrack)`, `pause()`, `resume()`, `stop()` che delegano al backend e aggiornano lo stato.
  - `final audioBackendProvider = Provider<AudioBackend>((ref) => SilentAudioBackend());`
  - `final playbackControllerProvider = NotifierProvider<PlaybackController, PlaybackState>(PlaybackController.new);`

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/features/soundscapes/playback_controller_test.dart`:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/soundscapes/audio_backend.dart';
import 'package:open_well_being/features/soundscapes/playback_controller.dart';
import 'package:open_well_being/features/soundscapes/soundscape_catalog.dart';

class _RecordingBackend implements AudioBackend {
  final List<String> events = [];
  @override
  Future<void> play(String source) async => events.add('play:$source');
  @override
  Future<void> pause() async => events.add('pause');
  @override
  Future<void> stop() async => events.add('stop');
}

void main() {
  test('play imposta track + isPlaying e chiama il backend', () async {
    final backend = _RecordingBackend();
    final container = ProviderContainer(
      overrides: [audioBackendProvider.overrideWithValue(backend)],
    );
    addTearDown(container.dispose);

    final track = soundscapeCatalog.first;
    await container.read(playbackControllerProvider.notifier).play(track);

    final state = container.read(playbackControllerProvider);
    expect(state.track?.id, track.id);
    expect(state.isPlaying, true);
    expect(backend.events, contains('play:${track.asset}'));
  });

  test('pause e stop aggiornano lo stato', () async {
    final backend = _RecordingBackend();
    final container = ProviderContainer(
      overrides: [audioBackendProvider.overrideWithValue(backend)],
    );
    addTearDown(container.dispose);
    final ctrl = container.read(playbackControllerProvider.notifier);

    await ctrl.play(soundscapeCatalog.first);
    await ctrl.pause();
    expect(container.read(playbackControllerProvider).isPlaying, false);
    expect(container.read(playbackControllerProvider).track, isNotNull);

    await ctrl.stop();
    expect(container.read(playbackControllerProvider).track, isNull);
    expect(backend.events, containsAllInOrder(['pause', 'stop']));
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/soundscapes/playback_controller_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/soundscapes/audio_backend.dart`:
```dart
abstract class AudioBackend {
  Future<void> play(String source);
  Future<void> pause();
  Future<void> stop();
}

/// Backend di default: non emette suono. Il backend reale (just_audio /
/// audio_service, con file CC0 e controlli da lock-screen) è un follow-up.
class SilentAudioBackend implements AudioBackend {
  const SilentAudioBackend();
  @override
  Future<void> play(String source) async {}
  @override
  Future<void> pause() async {}
  @override
  Future<void> stop() async {}
}
```

`lib/features/soundscapes/playback_controller.dart`:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'audio_backend.dart';
import 'soundscape_track.dart';

class PlaybackState {
  const PlaybackState({this.track, this.isPlaying = false});
  final SoundscapeTrack? track;
  final bool isPlaying;

  PlaybackState copyWith({SoundscapeTrack? track, bool? isPlaying}) =>
      PlaybackState(track: track ?? this.track, isPlaying: isPlaying ?? this.isPlaying);
}

final audioBackendProvider = Provider<AudioBackend>((ref) => const SilentAudioBackend());

final playbackControllerProvider =
    NotifierProvider<PlaybackController, PlaybackState>(PlaybackController.new);

class PlaybackController extends Notifier<PlaybackState> {
  @override
  PlaybackState build() => const PlaybackState();

  AudioBackend get _backend => ref.read(audioBackendProvider);

  Future<void> play(SoundscapeTrack track) async {
    await _backend.play(track.asset);
    state = PlaybackState(track: track, isPlaying: true);
  }

  Future<void> pause() async {
    await _backend.pause();
    state = state.copyWith(isPlaying: false);
  }

  Future<void> resume() async {
    final track = state.track;
    if (track == null) return;
    await _backend.play(track.asset);
    state = state.copyWith(isPlaying: true);
  }

  Future<void> stop() async {
    await _backend.stop();
    state = const PlaybackState();
  }
}
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/soundscapes/playback_controller_test.dart && flutter analyze
```
Expected: PASS (2 test), analyze pulito.
```bash
git add lib/features/soundscapes/audio_backend.dart lib/features/soundscapes/playback_controller.dart test/features/soundscapes/playback_controller_test.dart
git commit -m "feat: AudioBackend (silent default) + PlaybackController (stato riproduzione)"
```

---

### Task 3: SoundscapeList + MiniPlayer (widget)

**Files:**
- Create: `lib/features/soundscapes/soundscape_list.dart`
- Create: `lib/features/soundscapes/mini_player.dart`
- Test: `test/features/soundscapes/soundscape_list_test.dart`

**Interfaces:**
- Consumes: `soundscapes`, `soundscapeCategoryLabels`, `playbackControllerProvider`, `PlaybackState`.
- Produces:
  - `class SoundscapeList extends ConsumerWidget` — lista dei `soundscapeCatalog` come card (titolo, "categoria · N min") con un `IconButton` play/pause: se è il brano corrente ed è in riproduzione mostra pausa (→ `pause()`), altrimenti play (→ `play(track)`).
  - `class MiniPlayer extends ConsumerWidget` — se `playbackControllerProvider.track != null`, mostra una barra col titolo del brano e un play/pause; altrimenti `SizedBox.shrink()`.

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/features/soundscapes/soundscape_list_test.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/soundscapes/mini_player.dart';
import 'package:open_well_being/features/soundscapes/soundscape_catalog.dart';
import 'package:open_well_being/features/soundscapes/soundscape_list.dart';

void main() {
  testWidgets('play di un brano mostra il mini-player col titolo', (tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: Column(children: [Expanded(child: SoundscapeList()), MiniPlayer()]),
        ),
      ),
    ));
    await tester.pump();

    final first = soundscapeCatalog.first;
    expect(find.text(first.title), findsWidgets);

    // play del primo brano
    await tester.tap(find.byIcon(Icons.play_arrow).first);
    await tester.pump();

    // il mini-player ora mostra il titolo del brano e l'icona pausa
    expect(find.byIcon(Icons.pause), findsWidgets);
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/soundscapes/soundscape_list_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/soundscapes/soundscape_list.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'playback_controller.dart';
import 'soundscape_catalog.dart';
import 'soundscape_track.dart';

class SoundscapeList extends ConsumerWidget {
  const SoundscapeList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playbackControllerProvider);
    final ctrl = ref.read(playbackControllerProvider.notifier);
    return ListView(
      children: [
        for (final t in soundscapes())
          Card(
            child: ListTile(
              title: Text(t.title),
              subtitle: Text('${soundscapeCategoryLabels[t.category]} · ${t.minutes} min'),
              trailing: IconButton(
                icon: Icon(
                  (state.track?.id == t.id && state.isPlaying)
                      ? Icons.pause
                      : Icons.play_arrow,
                ),
                onPressed: () {
                  if (state.track?.id == t.id && state.isPlaying) {
                    ctrl.pause();
                  } else {
                    ctrl.play(t);
                  }
                },
              ),
            ),
          ),
      ],
    );
  }
}
```

`lib/features/soundscapes/mini_player.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'playback_controller.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playbackControllerProvider);
    final ctrl = ref.read(playbackControllerProvider.notifier);
    final track = state.track;
    if (track == null) return const SizedBox.shrink();
    return Material(
      elevation: 8,
      child: ListTile(
        title: Text(track.title),
        trailing: IconButton(
          icon: Icon(state.isPlaying ? Icons.pause : Icons.play_arrow),
          onPressed: () => state.isPlaying ? ctrl.pause() : ctrl.resume(),
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/soundscapes/soundscape_list_test.dart && flutter analyze
```
Expected: PASS (1 test), analyze pulito.
```bash
git add lib/features/soundscapes/soundscape_list.dart lib/features/soundscapes/mini_player.dart test/features/soundscapes/soundscape_list_test.dart
git commit -m "feat: SoundscapeList + MiniPlayer (UI riproduzione reattiva)"
```

---

### Task 4: Integrazione in LibraryPage (Articoli / Suoni + mini-player)

**Files:**
- Modify: `lib/features/learn/library_page.dart`
- Test: `test/features/learn/library_page_test.dart`

**Interfaces:**
- Consumes: `SoundscapeList`, `MiniPlayer`.
- Produces: `LibraryPage` con un selettore in alto `SegmentedButton`/`ChoiceChip` "Articoli" / "Suoni"; "Articoli" mostra i filtri+lista esistenti, "Suoni" mostra `SoundscapeList`; in fondo, sempre, un `MiniPlayer` (si auto-nasconde se non c'è riproduzione).

- [ ] **Step 1: Aggiungi i test (falliscono)**

In `test/features/learn/library_page_test.dart` aggiungi (l'harness avvolge già in `Scaffold(body: LibraryPage())`; serve un `ProviderScope` — se non presente, aggiungilo attorno):
```dart
  testWidgets('passando a Suoni mostra i soundscapes', (tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(home: Scaffold(body: LibraryPage())),
    ));
    await tester.pump();
    await tester.tap(find.text('Suoni'));
    await tester.pump();
    expect(find.text('Pioggia d\'autunno'), findsOneWidget);
  });
```
> Se i test esistenti del file montano `LibraryPage` senza `ProviderScope`, aggiungi `ProviderScope` attorno (ora la pagina usa provider Riverpod). NON cambiare le asserzioni esistenti su Articoli/filtri.

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/learn/library_page_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

In `lib/features/learn/library_page.dart`:
- importa `../soundscapes/soundscape_list.dart` e `../soundscapes/mini_player.dart`.
- aggiungi uno stato `int _section = 0; // 0 = Articoli, 1 = Suoni`.
- in cima alla `Column` aggiungi un selettore di sezione (es. `SegmentedButton<int>` o due `ChoiceChip` "Articoli"/"Suoni") che imposta `_section`.
- mostra condizionalmente: se `_section == 0` i filtri categoria + la lista articoli esistenti (dentro un `Expanded`); se `_section == 1` un `Expanded(child: SoundscapeList())`.
- dopo l'`Expanded`, aggiungi sempre `const MiniPlayer()` (si nasconde da solo se non c'è riproduzione).

Esempio di struttura del `build` (adatta ai widget esistenti, NON duplicare la logica articoli — riusala):
```dart
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Wrap(
            spacing: 8,
            children: [
              ChoiceChip(label: const Text('Articoli'), selected: _section == 0,
                  onSelected: (_) => setState(() => _section = 0)),
              ChoiceChip(label: const Text('Suoni'), selected: _section == 1,
                  onSelected: (_) => setState(() => _section = 1)),
            ],
          ),
        ),
        if (_section == 0) ...[
          // i filtri categoria esistenti
          // (sposta qui i ChoiceChip dei LearnCategory già presenti)
          Expanded(child: /* la ListView di articoli esistente */),
        ] else
          const Expanded(child: SoundscapeList()),
        const MiniPlayer(),
      ],
    );
```
Mantieni intatta la logica di filtro articoli e la navigazione al lettore.

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`, tutti verdi; analyze pulito.

- [ ] **Step 5: Commit**

```bash
git add lib/features/learn/library_page.dart test/features/learn/library_page_test.dart
git commit -m "feat: Libreria con sezioni Articoli/Suoni + mini-player"
```

---

## Verifica finale del piano

- [ ] `export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo EXIT=$?` → `EXIT=0`, tutti verdi.
- [ ] `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura spec:** ✅ catalogo soundscapes (Task 1), motore di riproduzione dietro astrazione + stato reattivo (Task 2), UI lista + mini-player (Task 3), integrazione Libreria con Articoli/Suoni (Task 4). **Deferito (documentato):** backend reale `just_audio`/`audio_service`, file audio CC0 (+ voci `assets:` in pubspec), riproduzione in background/lock-screen, seek/scrubbing.

**Scan placeholder:** ✅ nessun TBD; codice/comandi reali; note sul ripple dei test e sul riuso della logica articoli esplicite.

**Coerenza tipi:** ✅ `SoundscapeTrack`/`soundscapeCatalog`/`soundscapes`/`AudioBackend`/`SilentAudioBackend`/`PlaybackState`/`PlaybackController`/`audioBackendProvider`/`playbackControllerProvider`/`SoundscapeList`/`MiniPlayer` coerenti tra definizione e uso. `LibraryPage` resta una pagina-tab senza Scaffold proprio (lezione Piani 07/08).
