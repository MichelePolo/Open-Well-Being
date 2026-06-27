# Asset per App Store (iOS)

> Asset e metadata per la pubblicazione iOS di **Eliza**. Complementa `docs/store/` (Play Store).
> Piano di riferimento: `docs/superpowers/plans/2026-06-26-ios-port.md` (Task 9).

## Screenshot (`screenshots/`)
Set committato: **12 PNG a 1320×2868** (iPhone 17 Pro Max, **6.9"** — il formato richiesto da
App Store Connect), in **IT** (lingua primaria) e **EN**, **senza debug banner**.

6 schermate per lingua: `01-onboarding`, `02-goals`, `03-sync`, `04-home`, `05-library`, `06-reader`.
Naming: `<lingua>-<nn>-<schermata>.png` → es. `it-04-home.png`, `en-06-reader.png`.

### Come rigenerarli (harness `integration_test`)
Gli screenshot sono prodotti in modo riproducibile, navigando i flussi reali. Nessuna cattura manuale:
```bash
export PATH="$PATH:$HOME/development/flutter/bin"
xcrun simctl boot "iPhone 17 Pro Max"
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/screenshots_test.dart \
  -d "iPhone 17 Pro Max" --dart-define=SHOT_LOCALE=it   # poi =en
```
La lingua è imposta via `--dart-define=SHOT_LOCALE` (il test forza `locale:` nel MaterialApp); i dati
sono in-memory (onboarding sempre mostrato). Per un altro formato, cambiare il device `-d`.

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
