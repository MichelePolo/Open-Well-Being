# Piano 18 — Audio in background + lock-screen (audio_service) — Implementation Plan

> **For agentic workers:** Task 1 in superpowers:subagent-driven-development (headless TDD). **Task 2 è emulatore-only** (verifica su AVD x86_64). Completa l'audio del Piano 16 (riproduzione foreground → background + controlli da lock-screen/notifica).

**Goal:** Riproduzione audio in **background** con **controlli da notifica e lock-screen** via `audio_service` (che ospita `just_audio` in un foreground service con MediaSession). Verificabile su emulatore x86_64.

**Architecture:** Il seam `AudioBackend`/`PlaybackController`/`MiniPlayer` esiste (Piani 09/16). Per mostrare cosa suona al sistema serve il titolo della traccia → Task 1 (headless) cambia `AudioBackend.play` per trasportare la `SoundscapeTrack`. Task 2 (emulatore) introduce un `AudioHandler` (wrappa just_audio, espone MediaItem + playbackState) e un `AudioServiceBackend` che vi delega, con setup Android.

**Tech Stack:** Flutter, flutter_riverpod, just_audio, audio_service, flutter_test.

## Global Constraints

- `SilentAudioBackend` **resta** default per i test headless; il backend reale (audio_service) è override in `main`.
- **DEFERITO**: sincronizzazione inversa stato-di-sistema → `PlaybackController` (se l'utente mette in pausa dal lock-screen, il MiniPlayer in-app potrebbe non rifletterlo subito). In questo piano: comandi app→sistema e controlli di sistema sull'audio. Sync bidirezionale = follow-up.
- TDD per Task 1; `flutter analyze` pulito. Comandi flutter: prefissare `export PATH="$PATH:$HOME/development/flutter/bin"`. Suite intera con `timeout 420`.

---

### Task 1: Il seam audio trasporta la traccia (per il MediaItem) — HEADLESS

**Files:**
- Modify: `lib/features/soundscapes/audio_backend.dart` (`play(SoundscapeTrack track)`)
- Modify: `lib/features/soundscapes/just_audio_backend.dart` (usa `track.asset`)
- Modify: `lib/features/soundscapes/playback_controller.dart` (passa la track)
- Test: `test/features/soundscapes/playback_controller_test.dart` (+ eventuali fake da aggiornare)

**Interfaces:**
- `abstract class AudioBackend { Future<void> play(SoundscapeTrack track); Future<void> pause(); Future<void> stop(); }`
- `SilentAudioBackend.play(SoundscapeTrack track) async {}`.
- `JustAudioBackend.play(SoundscapeTrack track)` → usa `track.asset` (logica invariata, solo firma).
- `PlaybackController.play(track)` → `_backend.play(track)`; `resume()` → `_backend.play(state.track!)`.

- [ ] **Step 1: Aggiorna i test (falliscono)**

In `playback_controller_test.dart` (e ovunque un fake implementi `AudioBackend`): aggiorna la firma a `play(SoundscapeTrack track)`; il `_RecordingBackend` registra es. `track.asset` o `track.id`. Aggiungi/мantieni l'asserzione che `play` riceve la traccia attesa. (Cerca i fake con `grep -rn "implements AudioBackend" test/`.)

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/soundscapes/`
Expected: FAIL (firma cambiata).

- [ ] **Step 3: Implementa**

- `audio_backend.dart`: importa `soundscape_track.dart`; `play(SoundscapeTrack track)`; aggiorna `SilentAudioBackend`.
- `just_audio_backend.dart`: `play(SoundscapeTrack track)` → internamente `final source = track.asset;` poi logica esistente (cache su `track.asset`).
- `playback_controller.dart`: `_backend.play(track)` in `play`; in `resume` `_backend.play(state.track!)`.

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`; analyze pulito.
```bash
git add lib/features/soundscapes/audio_backend.dart lib/features/soundscapes/just_audio_backend.dart lib/features/soundscapes/playback_controller.dart test/features/soundscapes/
git commit -m "refactor(audio): AudioBackend.play trasporta la SoundscapeTrack (per MediaItem)"
```

---

### Task 2: 🟢 EMULATORE — audio_service (background + lock-screen)

> ⚠️ **NON dimostrabile con `flutter test`.** Verifica su emulatore x86_64. Tenere la suite headless verde (Task 1) e `flutter analyze` pulito.

**Files:**
- Modify: `pubspec.yaml` (`audio_service: ^0.18.18`)
- Create: `lib/features/soundscapes/owb_audio_handler.dart` (`OwbAudioHandler extends BaseAudioHandler`)
- Create: `lib/features/soundscapes/audio_service_backend.dart` (`AudioServiceBackend implements AudioBackend`)
- Modify: `lib/main.dart` (`AudioService.init(...)` + override `audioBackendProvider`)
- Modify: `android/app/src/main/AndroidManifest.xml` (service + receiver + permessi)
- Modify: `android/app/src/main/kotlin/.../MainActivity.kt` (estende `AudioServiceActivity`)

**Passi:**
- [ ] `pubspec`: aggiungi `audio_service: ^0.18.18`; `flutter pub get`.
- [ ] `OwbAudioHandler extends BaseAudioHandler` con un `AudioPlayer` di just_audio:
  - `Future<void> playTrack(SoundscapeTrack t)`: `mediaItem.add(MediaItem(id: t.asset, title: t.title, album: 'Soundscapes'))`; `await _player.setAsset(t.asset); await _player.setLoopMode(LoopMode.one);` poi `play()`.
  - override `play()` → `unawaited(_player.play())` (loop: non attendere) + broadcast stato; `pause()` → `_player.pause()`; `stop()` → `_player.stop()` + `super.stop()`.
  - inoltra lo stato del player a `playbackState.add(PlaybackState(controls: [...], processingState: ..., playing: ...))` ascoltando `_player.playerStateStream`.
- [ ] `AudioServiceBackend implements AudioBackend` (delega all'handler): `play(track)` → `_handler.playTrack(track)`; `pause()` → `_handler.pause()`; `stop()` → `_handler.stop()`.
- [ ] `main.dart`: `final handler = await AudioService.init(builder: () => OwbAudioHandler(), config: const AudioServiceConfig(androidNotificationChannelId: 'com.openwellbeing.audio', androidNotificationChannelName: 'Soundscapes', androidStopForegroundOnPause: true));` poi override `audioBackendProvider.overrideWithValue(AudioServiceBackend(handler))`.
- [ ] **AndroidManifest** (dentro `<application>`): service `com.ryanheise.audioservice.AudioService` (`foregroundServiceType="mediaPlayback"`, intent-filter `android.media.browse.MediaBrowserService`) + receiver `com.ryanheise.audioservice.MediaButtonReceiver` (intent-filter `MEDIA_BUTTON`). Permessi: `WAKE_LOCK`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`.
- [ ] **MainActivity.kt**: estendi `com.ryanheise.audioservice.AudioServiceActivity` (al posto di `FlutterActivity`).
- [ ] **Verifica sull'emulatore**: Libreria → Suoni → play → compare la **notifica media** con titolo + controlli; metti in pausa/riprendi/stop **dalla notifica**; metti l'app in **background** (home) → l'audio continua; blocca lo schermo → controlli sul **lock-screen**. Controllo: `adb shell dumpsys media_session` mostra una sessione attiva della nostra app; la notifica media è presente in `adb shell dumpsys notification`.
- [ ] Commit: `feat(audio): background + lock-screen via audio_service [emulator-verified]`.

---

## Verifica finale (Task 1, headless)

- [ ] `export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo EXIT=$?` → `EXIT=0`.
- [ ] `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura:** ✅ seam audio con metadati traccia (Task 1, headless); background + lock-screen via audio_service (Task 2, emulatore). **Deferito:** sync inverso stato-di-sistema → PlaybackController; brani CC0 curati (placeholder generati). **Coerenza:** SilentAudioBackend default per i test; backend reale solo override in main; `unawaited(play())` mantenuto (loop). Gemma resta l'unico arm64-only.
