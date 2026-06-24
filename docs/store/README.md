# Asset per lo store (Play Store)

## Splash screen
Generato con `flutter_native_splash` (config in `pubspec.yaml`):
sfondo `#FDFBF7` (cream) + icona app, varianti standard / Android 12 / dark.
Rigenerare con: `dart run flutter_native_splash:create`.

## Icona app
`flutter_launcher_icons` (adaptive, scena tramonto). Vedi `assets/icon/icon.png`.

## Screenshot (`screenshots/`)
Catturati da emulatore Pixel 7a (1080×2400), build **release** (niente debug banner).
Set IT (lingua primaria) + onboarding EN come prova dell'i18n.
- `it-01-onboarding.png` — schermata di benvenuto
- `it-02-home.png` — Home: check-in umore, abitudini, suggerimento del giorno
- `it-03-library.png` — Libreria: articoli/esercizi filtrabili per categoria
- `it-04-reader.png` — lettore di un contenuto (con disclaimer educativo)
- `en-01-onboarding.png` — onboarding in inglese (i18n)

Da fare prima della pubblicazione: feature graphic (1024×500), eventuali screenshot
aggiuntivi (Statistiche con dati, Chat con Eliza), e screenshot localizzati EN completi.
