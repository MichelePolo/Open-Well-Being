# Asset per lo store (Play Store)

## Splash screen
Generato con `flutter_native_splash` (config in `pubspec.yaml`):
sfondo `#FDFBF7` (cream) + icona app, varianti standard / Android 12 / dark.
Rigenerare con: `dart run flutter_native_splash:create`.

## Icona app
`flutter_launcher_icons` (adaptive, scena tramonto). Vedi `assets/icon/icon.png`.

## Feature graphic
`feature-graphic.png` (1024×500) — banner store on-brand (gradiente tramonto + nome + claim).
Rigenerabile dallo script in cronologia (PIL).

## Screenshot (`screenshots/`)
Catturati da emulatore Pixel 7a (1080×2400), build **release** (niente debug banner).
Set completo **IT** (lingua primaria) e **EN**:
- `it-01..04` / `en-01..04`: onboarding, Home (umore+abitudini+suggerimento),
  Libreria (articoli/esercizi filtrabili), lettore di un contenuto (con disclaimer).

Da fare prima della pubblicazione: eventuali screenshot aggiuntivi (Statistiche con dati,
Chat con Eliza). Per cambiare lingua dell'emulatore: `adb root; adb shell setprop persist.sys.locale <it-IT|en-US>; adb shell setprop ctl.restart zygote`.
