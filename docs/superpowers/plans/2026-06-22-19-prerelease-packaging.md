# Piano 19 — Pre-rilascio: nome, i18n (avvio), icona, build arm64/.aab — Implementation Plan

> **For agentic workers:** Task 1 in superpowers:subagent-driven-development (headless TDD). **Task 2 è confezionamento** (asset + Gradle) — verifica costruendo, non con `flutter test`.

**Goal:** Passi di confezionamento pre-rilascio: **nome app** leggibile, **fondamenta i18n** (flutter_localizations + gen_l10n, IT/EN, alcune stringhe migrate come prova), **icona** app, **build di release arm64-only + App Bundle `.aab`** (dimezza la dimensione).

**Tech Stack:** Flutter, flutter_localizations, intl, flutter_launcher_icons.

## Global Constraints

- i18n è un **avvio**: si stabilisce l'infrastruttura e si migra un piccolo set rappresentativo di stringhe (label dei tab + titolo). Il resto è migrazione incrementale (follow-up).
- ABI: `defaultConfig` resta **arm64-v8a + x86_64** (emulatore in debug); la **release** restringe a **arm64-v8a** (no armeabi-v7a: litertlm non lo supporta; no x86_64: peso morto sul Pixel).
- `flutter analyze` pulito; suite headless verde. Comandi flutter: prefissare `export PATH="$PATH:$HOME/development/flutter/bin"`. Suite intera con `timeout 420`.

---

### Task 1: i18n (avvio) + nome app — HEADLESS

**Files:**
- Modify: `pubspec.yaml` (`flutter_localizations`, `intl`, `generate: true`)
- Create: `l10n.yaml`
- Create: `lib/l10n/app_it.arb`, `lib/l10n/app_en.arb`
- Modify: `lib/main.dart` (MaterialApp: `localizationsDelegates`, `supportedLocales`, `title`)
- Modify: `lib/features/shell/app_shell.dart` (label tab da `AppLocalizations`)
- Modify: `android/app/src/main/AndroidManifest.xml` (`android:label="Open Well-Being"`)
- Test: `test/l10n/localization_test.dart`

**Interfaces:**
- `l10n.yaml`: `arb-dir: lib/l10n`, `template-arb-file: app_it.arb`, `output-localization-file: app_localizations.dart`.
- ARB con chiavi (almeno): `appTitle`, `navHome`, `navChat`, `navLibrary`. IT: "Open Well-Being","Home","Chat","Libreria"; EN: "Open Well-Being","Home","Chat","Library".
- MaterialApp: `onGenerateTitle: (ctx) => AppLocalizations.of(ctx)!.appTitle`, `localizationsDelegates: AppLocalizations.localizationsDelegates`, `supportedLocales: AppLocalizations.supportedLocales`.
- AppShell usa `AppLocalizations.of(context)!.navHome/navChat/navLibrary` per le label.

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/l10n/localization_test.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/l10n/app_localizations.dart';

Widget _probe(Locale locale) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (ctx) => Text(AppLocalizations.of(ctx)!.navLibrary),
      ),
    );

void main() {
  testWidgets('label localizzata IT vs EN', (tester) async {
    await tester.pumpWidget(_probe(const Locale('it')));
    expect(find.text('Libreria'), findsOneWidget);

    await tester.pumpWidget(_probe(const Locale('en')));
    await tester.pump();
    expect(find.text('Library'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter pub get; flutter test test/l10n/localization_test.dart`
Expected: FAIL (AppLocalizations non ancora generato).

- [ ] **Step 3: Implementa**

- `pubspec.yaml`: sotto `dependencies` aggiungi `flutter_localizations: { sdk: flutter }` e `intl: any`; sotto `flutter:` metti `generate: true`.
- `l10n.yaml` come da interfacce.
- crea i due ARB; `flutter pub get` (genera `lib/l10n/app_localizations.dart` — NON committarlo se finisce in `.dart_tool`, ma con `synthetic-package: false` finisce in `lib/l10n/`; vedi nota).
- in `l10n.yaml` aggiungi `synthetic-package: false` e `output-dir: lib/l10n` così l'import `package:open_well_being/l10n/app_localizations.dart` funziona.
- `main.dart`: importa `l10n/app_localizations.dart`; MaterialApp con `onGenerateTitle`, `localizationsDelegates`, `supportedLocales` (rimuovi `title:` statico).
- `app_shell.dart`: sostituisci le label hardcoded dei tab con `AppLocalizations.of(context)!.navHome/navChat/navLibrary`.
- AndroidManifest: `android:label="Open Well-Being"`.

> NB generazione: con `generate: true` + `l10n.yaml` (`synthetic-package: false`, `output-dir: lib/l10n`, `nullable-getter: false` opzionale), `flutter gen-l10n` (o `flutter pub get`) crea `lib/l10n/app_localizations.dart`. Verifica l'import esatto e aggiusta se il path generato differisce.

- [ ] **Step 4: Esegui (PASSA) + suite intera + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`; analyze pulito.
```bash
git add pubspec.yaml pubspec.lock l10n.yaml lib/l10n/ lib/main.dart lib/features/shell/app_shell.dart android/app/src/main/AndroidManifest.xml test/l10n/
git commit -m "feat(i18n): fondamenta localizzazione IT/EN + nome app 'Open Well-Being'"
```

---

### Task 2: 🔧 Icona app + build release arm64-only / .aab (confezionamento)

> Non testabile con `flutter test`. Verifica: `flutter analyze` pulito + build di release che riesce e APK dimezzato.

**Files:**
- Create: `assets/icon/icon.png` (1024×1024, generato) [+ eventuale `icon_fg.png` per adaptive]
- Modify: `pubspec.yaml` (`flutter_launcher_icons` dev dep + config)
- Generated: `android/app/src/main/res/mipmap-*/` (icone)
- Modify: `android/app/build.gradle.kts` (release abiFilters = arm64-v8a)

**Passi:**
- [ ] **Genera l'icona** 1024×1024 (pubblico dominio, on-brand: sfondo pastello caldo, glifo semplice). Strumenti: Python PIL se disponibile, altrimenti ImageMagick (`convert`); fallback: rettangolo arrotondato tinta unita + iniziale. Salva in `assets/icon/icon.png`.
- [ ] `pubspec.yaml`: aggiungi `flutter_launcher_icons: ^0.14.1` in `dev_dependencies` e una sezione config:
  ```yaml
  flutter_launcher_icons:
    android: true
    ios: false
    image_path: "assets/icon/icon.png"
    min_sdk_android: 24
  ```
  `flutter pub get` poi `dart run flutter_launcher_icons`. Committa i mipmap generati.
- [ ] **Build arm64-only**: in `android/app/build.gradle.kts`, nel blocco `buildTypes { release { ... } }` aggiungi:
  ```kotlin
  ndk { abiFilters.clear(); abiFilters.add("arm64-v8a") }
  ```
  (defaultConfig resta arm64+x86_64 per il debug/emulatore).
- [ ] **Verifica build**:
  - `flutter build apk --release --dart-define-from-file=config.json` → APK **~80–90 MB** (era ~158): conferma il dimezzamento.
  - `flutter build appbundle --release --dart-define-from-file=config.json` → `.aab` prodotto.
  - `flutter analyze` pulito; suite headless ancora verde.
- [ ] Commit: `chore(release): icona app + release arm64-only + App Bundle`.

> NB: l'APK di release ora è **arm64-only** → installabile sul Pixel, NON sull'emulatore x86_64 (lì usare il debug, che resta multi-ABI). Il `.aab` è per lo store (consegna per-ABI).

---

## Verifica finale (Task 1, headless)

- [ ] `export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo EXIT=$?` → `EXIT=0`.
- [ ] `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura:** ✅ nome app + fondamenta i18n IT/EN con stringhe-prova (Task 1, headless); icona + release arm64-only + `.aab` (Task 2, confezionamento). **Avvio, non completamento:** migrazione integrale delle stringhe a i18n = follow-up incrementale; icona = placeholder generato sostituibile; firma di release reale + iOS = altri item del backlog. **Coerenza:** debug resta multi-ABI (emulatore ok); release arm64-only (Pixel/store).
