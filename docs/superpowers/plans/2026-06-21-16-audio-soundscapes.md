# Piano 16 — Audio soundscapes reali (just_audio) — Implementation Plan

> **For agentic workers:** Task 1 in superpowers:subagent-driven-development (headless TDD). **Task 2 è emulatore-only** (verifica su AVD x86_64). Completa il parziale audio del Piano 09 (riproduzione reale; background/lock-screen restano follow-up).

**Goal:** Far suonare davvero i soundscapes: backend `just_audio` reale dietro l'astrazione `AudioBackend`, file audio CC0 (generati) nel bundle, + pulsante **stop** nel MiniPlayer (debito Piano 09). Verificabile su emulatore x86_64.

**Architecture:** L'astrazione `AudioBackend` (default `SilentAudioBackend`), `PlaybackController`, `SoundscapeList`, `MiniPlayer`, catalogo e integrazione Libreria esistono già (Piano 09). Questo piano: (1) stop nel MiniPlayer (headless), (2) `JustAudioBackend` reale + asset CC0 + override provider, verificati sull'emulatore.

**Tech Stack:** Flutter, flutter_riverpod, just_audio, flutter_test.

## Global Constraints

- `SilentAudioBackend` **resta** il default per i test headless; `JustAudioBackend` è override in `main`.
- File audio **generati** (sine/noise loopabili) → pubblico dominio; placeholder sostituibili con brani CC0 curati. Loop tramite just_audio.
- **Background/lock-screen (`audio_service`) DEFERITO** (follow-up): qui solo riproduzione foreground.
- TDD per Task 1; `flutter analyze` pulito. Comandi flutter: prefissare `export PATH="$PATH:$HOME/development/flutter/bin"`. Suite intera con `timeout 420`.

---

### Task 1: Pulsante stop nel MiniPlayer — HEADLESS

**Files:**
- Modify: `lib/features/soundscapes/mini_player.dart`
- Test: `test/features/soundscapes/soundscape_list_test.dart` (o un nuovo `mini_player_test.dart`)

**Interfaces:**
- `MiniPlayer`: oltre a play/pause, un `IconButton` **stop** (`Icons.stop`) che chiama `playbackControllerProvider.notifier.stop()` (azzera lo stato → il MiniPlayer si nasconde).

- [ ] **Step 1: Aggiungi il test (fallisce)**

In un test widget (riusa il pattern di `soundscape_list_test.dart`): avvia la riproduzione di un brano (compare il MiniPlayer), poi tappa il pulsante **stop** → il MiniPlayer scompare (`find.byType(MiniPlayer)` mostra `SizedBox.shrink`, cioè niente titolo). Esempio asserzione: dopo lo stop, `expect(find.text(track.title), findsNothing)` nel mini-player (o `find.byIcon(Icons.stop) → findsNothing`).

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/soundscapes/`
Expected: FAIL.

- [ ] **Step 3: Implementa**

In `mini_player.dart`, nel `trailing`, sostituisci l'`IconButton` singolo con una `Row(mainAxisSize: min, children: [play/pause, stop])`:
```dart
trailing: Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    IconButton(
      icon: Icon(state.isPlaying ? Icons.pause : Icons.play_arrow),
      onPressed: () => state.isPlaying ? ctrl.pause() : ctrl.resume(),
    ),
    IconButton(
      icon: const Icon(Icons.stop),
      tooltip: 'Ferma',
      onPressed: ctrl.stop,
    ),
  ],
),
```

- [ ] **Step 4: Esegui (PASSA) + suite intera + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`; analyze pulito.
```bash
git add lib/features/soundscapes/mini_player.dart test/features/soundscapes/
git commit -m "feat(audio): pulsante stop nel MiniPlayer (debito Piano 09)"
```

---

### Task 2: 🟢 EMULATORE — JustAudioBackend + asset CC0 + verifica

> ⚠️ **NON dimostrabile con `flutter test`.** Verifica sull'emulatore (riproduzione reale). Tenere la suite headless verde (Task 1) e `flutter analyze` pulito.

**Files:**
- Create: `assets/audio/pioggia.wav`, `onde-focus.wav`, `respiro-guidato.wav` (generati, loopabili)
- Modify: `pubspec.yaml` (dipendenza `just_audio`; sezione `assets:`)
- Modify: `lib/features/soundscapes/soundscape_catalog.dart` (estensioni asset → `.wav`)
- Create: `lib/features/soundscapes/just_audio_backend.dart` (`JustAudioBackend`)
- Modify: `lib/main.dart` (override `audioBackendProvider` con `JustAudioBackend`)

**Passi:**
- [ ] **Genera i file audio** (script Python stdlib, mono 22050Hz 16-bit, ~6s loopabili):
  - `pioggia.wav`: rumore bianco attenuato (passa-basso semplice / media mobile).
  - `onde-focus.wav`: rumore modulato in ampiezza da una sinusoide lenta (~0.1 Hz).
  - `respiro-guidato.wav`: sinusoide grave (~120 Hz) con inviluppo lento (inspira/espira).
  - Tieni i file piccoli (qualche centinaio di KB). Documenta che sono placeholder generati (pubblico dominio).
- [ ] `pubspec.yaml`: aggiungi `just_audio: ^0.9.42` e sotto `flutter:` la sezione:
  ```yaml
  assets:
    - assets/audio/
  ```
- [ ] Aggiorna `soundscape_catalog.dart`: cambia le estensioni asset da `.ogg` a `.wav` (path coerenti coi file generati).
- [ ] `JustAudioBackend implements AudioBackend` (usa `AudioPlayer` di just_audio):
  - `play(source)`: se `source` diverso dall'attuale → `await player.setAsset(source); player.setLoopMode(LoopMode.one);` poi `player.play()`. Se è lo stesso (resume) → solo `player.play()`.
  - `pause()`: `await player.pause()`.
  - `stop()`: `await player.stop()` (e azzera il source corrente per ri-caricare al prossimo play).
- [ ] `main.dart`: `audioBackendProvider.overrideWithValue(JustAudioBackend())` negli overrides del `ProviderScope`.
- [ ] **Verifica sull'emulatore** (`flutter emulators --launch pixel7a_api35`; `flutter run -d emulator-XXXX`):
  - Libreria → tab **Suoni** → premi play su un brano → **si sente l'audio** (volume emulatore su) e compare il MiniPlayer; pausa/riprendi funzionano; **stop** nasconde il player e ferma l'audio.
  - (Controllo log: nessuna eccezione di just_audio; `adb shell dumpsys audio` mostra un client audio attivo durante il play.)
- [ ] Commit: `feat(audio): JustAudioBackend reale + soundscapes CC0 nel bundle [emulator-verified]`.

---

## Verifica finale (Task 1, headless)

- [ ] `export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo EXIT=$?` → `EXIT=0`.
- [ ] `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura:** ✅ stop MiniPlayer (Task 1, headless); riproduzione reale just_audio + asset CC0 generati (Task 2, emulatore). **Deferito (documentato):** background + lock-screen (`audio_service`) — integrazione separata; brani CC0 curati al posto dei placeholder generati.

**Coerenza:** astrazione `AudioBackend`/`PlaybackController` riusata; default `SilentAudioBackend` per headless; `JustAudioBackend` solo override in main. Catalogo e UI invariati salvo estensioni asset e pulsante stop.
