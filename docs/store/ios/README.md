# Asset per App Store (iOS)

> Asset e metadata per la pubblicazione iOS di **Eliza**. Complementa `docs/store/` (Play Store).
> Piano di riferimento: `docs/superpowers/plans/2026-06-26-ios-port.md` (Task 9).

## Screenshot (`screenshots/`)
App Store richiede screenshot in formati specifici. Set minimo: **iPhone 6.9"/6.7"** (obbligatorio).
Consigliato anche **6.5"**. Catturati dal **simulatore** in build **debug/release** (niente debug banner),
in **IT** (lingua primaria) e **EN**.

Flussi da catturare (come per Android): onboarding, Home (umore+abitudini+suggerimento),
Libreria (articoli/esercizi filtrabili), lettore di un contenuto (con disclaimer).

Naming: `<lingua>-<pollici>-<nn>.png` → es. `it-67-01.png`, `en-65-03.png`.

### Come catturare dal simulatore
```bash
export PATH="$PATH:$HOME/development/flutter/bin"
xcrun simctl boot "iPhone 17 Pro Max"   # 6.9"
flutter run -d "iPhone 17 Pro Max" --dart-define-from-file=config.json
# in-app: naviga al flusso, poi Cmd+S nel Simulatore (o: xcrun simctl io booted screenshot out.png)
```
Per cambiare lingua del simulatore: Settings → General → Language & Region, oppure avviare con
`flutter run` e impostare la locale dal device.

## Metadata
- **Nome**: Eliza · **Sottotitolo/keyword**: riusare descrizione e keyword IT+EN dal Play Store
  (vedi `docs/store/`), adattando i limiti di caratteri App Store.
- **Categoria**: Salute e benessere (Health & Fitness).
- **Privacy policy URL**: pagina GitHub Pages esistente.
- **App Privacy**: "Data Not Collected".
- **Age rating**: 17+ (vedi `reviewer-notes.md`).
- **Export compliance**: esente (`ITSAppUsesNonExemptEncryption=false` già in Info.plist).

## Note per il revisore
Vedi [`reviewer-notes.md`](reviewer-notes.md) — da incollare nel campo App Review Information → Notes.

## Da completare (richiede simulatore/build)
- [ ] Catturare il set di screenshot IT + EN nei formati App Store.
- [ ] Screenshot aggiuntivi opzionali: Statistiche con dati, Chat con Eliza.
