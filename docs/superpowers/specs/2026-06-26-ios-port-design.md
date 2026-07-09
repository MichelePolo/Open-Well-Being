# Design — Port iOS (Spec #1: pubblicazione App Store, solo Gemma)

_2026-06-26 · approvato in brainstorming_

## Obiettivo
Rendere l'app Flutter esistente **compilabile, testabile e pubblicabile su App Store** a
**parità funzionale con l'attuale Android**, con la sola **Gemma on-device**. L'app non viene
riscritta: cambiano solo configurazione di piattaforma, asset e processo di pubblicazione.

## Decisioni (dal brainstorming)
- **Traguardo:** pubblicazione pubblica su App Store (percorso completo build → firma → review).
- **Prerequisiti utente:** ha **Mac + Xcode**. **Non** ha ancora Apple Developer Program, né
  iPhone fisico, né device Apple Intelligence.
- **AI iOS:** **solo Gemma on-device** in questa release (parità Android). `flutter_gemma_litertlm`
  supporta iOS (engine FFI; vision/audio su device fisico; simulatore CPU-only per il cap Metal
  256 MB). Niente Apple Foundation Models.
- **BYO-key cloud:** **fuori scope** → diventa **Spec #2** (feature cross-platform). Oggi è solo
  uno stub UI in `settings_page.dart` (radio `byo_key` + warning), nessun client cloud.
- **Testing:** smoke sul **simulatore** + **TestFlight a tester esterni** su iPhone reali.
- **Release:** **manuale** (Archive in Xcode → Transporter/Organizer → App Store Connect). No CI.

## Fuori scope (espliciti)
BYO-key cloud, Apple Foundation Models, automazione CI/CD (Fastlane/Codemagic), qualunque
modifica alla UI o alla logica funzionale.

## Stato di partenza (rilevato nel repo)
| Elemento | Valore | Nota |
|---|---|---|
| Bundle ID iOS | `com.openwellbeing.openWellBeing` | Da registrare su App Store Connect |
| Display name | `Eliza` (`CFBundleDisplayName`) | Nessun cambio |
| Deployment target | iOS 13.0 | Da verificare/alzare per `flutter_gemma_litertlm` |
| Icona | `assets/icon/icon.png` 1024², **senza alpha** | Pronta per App Store |
| Firebase | assente | Nessun `GoogleService-Info.plist` |
| `ios:` in icons/splash (`pubspec.yaml`) | `false` | Da abilitare e rigenerare |
| `AppDelegate.swift` | pattern `FlutterImplicitEngine`, minimale | Verificare setup notifiche |
| Podfile | **assente** | Generato al primo `flutter build ios` / `pod install` |
| Screenshot store | solo formato Android (`docs/store/screenshots`) | Da rifare nei formati App Store |

## 1. Configurazione di piattaforma (lavoro obbligato)
- **Icone & splash iOS:** `ios: true` in `flutter_launcher_icons` e `flutter_native_splash` nel
  `pubspec.yaml`, poi rigenerare (`dart run flutter_launcher_icons`,
  `dart run flutter_native_splash:create`). Icona già senza alpha → nessun rework grafico.
- **Deployment target → iOS 16.0:** `flutter_gemma` richiede **iOS 16.0** minimo. Allinearlo su
  `ios/Runner.xcodeproj/project.pbxproj` + `Podfile` (`platform :ios, '16.0'`) +
  `ios/Flutter/AppFrameworkInfo.plist` (oggi 13.0).
- **Memory entitlements (modelli grandi):** creare `ios/Runner/Runner.entitlements` con
  `com.apple.developer.kernel.extended-virtual-addressing`,
  `com.apple.developer.kernel.increased-memory-limit`,
  `com.apple.developer.kernel.increased-debugging-memory-limit`; cablarlo in `project.pbxproj`.
- **Podfile:** `use_frameworks! :linkage => :static` (richiesto da `flutter_gemma`).
- **`ios/Runner/Info.plist`:**
  - `UIBackgroundModes` → `audio` (per `audio_service` / controlli lock-screen).
  - `ITSAppUsesNonExemptEncryption` → `false` (solo keychain + HTTPS, crittografia esente → evita
    il prompt export ad ogni upload).
  - `UIFileSharingEnabled` → `true` e `NSLocalNetworkUsageDescription` (richiesti da `flutter_gemma`).
  - Nessuna usage-string fotocamera/microfono/posizione: l'app non li usa.
- **Notifiche locali:** verificare in `AppDelegate.swift` la registrazione
  `UNUserNotificationCenter` e la richiesta permesso runtime di `flutter_local_notifications` su
  iOS (richiesta esplicita, diversa da Android).
- **Privacy manifest (`PrivacyInfo.xcprivacy`):** assicurare che i plugin (`flutter_secure_storage`,
  `path_provider`, ecc.) portino il loro privacy manifest e, se serve, dichiarare le
  *Required Reason API*. Requisito di review dal 2024.
- **Keychain:** `flutter_secure_storage` via keychain, nessun entitlement extra (signing automatico).

## 2. Idoneità alla review App Store (rischi specifici dell'app)
App di **salute mentale con chat AI** → area a rischio rigetto. Mitigazioni, sfruttando asset già
presenti:
- **Salute / non-dispositivo-medico (Linee 1.4.1 / 5.1.1):** disclaimer "non è terapia né
  diagnosi" già nei contenuti → renderlo visibile in onboarding/chat e nella descrizione Store.
- **Contenuti generati da AI (Linea 1.2):** Apple richiede *filtro contenuti + segnalazione +
  blocco*. Già presenti: **crisis detector** (filtro) e azione **"Segnala"** sulle risposte
  (commit `df49350`) → documentarli nelle note per il revisore.
- **Age rating:** questionario verso **17+**; **age-gate 18+ sulla chat** già implementato → coerente.
- **Download modello post-install:** la `.litertlm` scaricata a runtime da HuggingFace sono *dati*
  (pesi), non codice eseguibile → conforme a 2.5.2; gestire UX di primo avvio e documentarlo.
- **App Privacy (nutrition label):** local-first, Gemma-only → **"Data Not Collected"**.

## 3. Strategia di test (simulatore + TestFlight esterno)
Smoke funzionale sul simulatore (Gemma CPU-only/lenta lì, accettato), poi **TestFlight a tester
esterni** che validano su iPhone reali: AI, audio in lock-screen, perf. Deliverable: una
**checklist di smoke** per i tester.

## 4. Pipeline di rilascio (manuale)
Archive in **Xcode** → upload con **Transporter/Organizer** su App Store Connect → TestFlight →
submit. Nessun setup CI in questa spec.

## 5. Sequenza di build
1. Config piattaforma (§1).
2. App gira su **simulatore** (smoke funzionale).
3. Asset Store + setup App Store Connect (§2): nuovi screenshot nei formati App Store, metadata
   IT/EN riusati, privacy label, age rating, export compliance.
4. Build firmata + **TestFlight** _(gate: Developer Program attivo)_.
5. Test esterni su iPhone reali.
6. **Submit** alla review.

## 6. Blocco esterno
**Apple Developer Program (99 USD/anno)** obbligatorio dal passo 4. I passi 1–3 procedono in
parallelo all'iscrizione.

## Follow-up (Spec #2)
Provider **BYO-key cloud** (client API + UI chiave in keychain + crisis-guardrail sul cloud +
aggiornamento privacy label/policy). Feature cross-platform: esce anche su Android.
