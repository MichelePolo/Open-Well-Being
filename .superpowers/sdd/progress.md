# Progress ledger — Piano 18 (Audio background + lock-screen)
Branch: worktree-plan-18-audio-bg
## Tasks (1 headless; 2 emulatore)
Task 1 (refactor AudioBackend.play(track)): complete (00b113f..75836d0). 155 verde.
Task 2 (audio_service background+lock-screen, EMULATORE): complete (75836d0..1fb3558). Verificato su emulatore x86_64: MediaSession active=true PLAYING con titolo "Pioggia d'autunno"/Soundscapes + MediaButtonReceiver; notifica media foreground-service (channel com.openwellbeing.audio, category=transport); AudioTrack state:started; in BACKGROUND (home) l'audio continua (position avanza). Headless 155 verde.
--- TASK 1 (headless) + TASK 2 (emulatore) COMPLETI ---

## Review finale Opus: "Pronto per il merge". Minor/debiti:
- JustAudioBackend ora dead code (non più referenziato) -> rimuovere o documentare.
- sync inverso controlli-di-sistema -> PlaybackController in-app deferito (debito UX più visibile).
- AudioPlayer/handler mai disposti (singleton app-life, tollerabile).
- lookup {ProcessingState->...}[..]! potenziale crash latente se just_audio aggiunge uno stato.
- placeholder audio (CC0 curati da finalizzare).
