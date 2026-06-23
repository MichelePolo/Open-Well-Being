# Piano 29 — Privacy policy + firma di release

**Goal:** Due item pre-rilascio indipendenti dal sign-off clinico.

## Task 1 — Privacy policy (testo + pagina in-app) — HEADLESS TDD
- `docs/legal/privacy-policy.md`: informativa GDPR/CCPA fedele alla realtà local-first
  (nessun account obbligatorio, nessun tracciamento/pubblicità, dati cifrati on-device, AI
  on-device; rete solo per il download del modello da HuggingFace; tap-to-call apre il dialer).
- `lib/features/settings/privacy_page.dart`: pagina che mostra l'informativa in-app.
- `settings_page.dart`: ListTile "Privacy" → `PrivacyPage`.
- Test: la pagina mostra le sezioni chiave; le Impostazioni hanno la voce "Privacy".
- ⚠️ Identità del Titolare + email di contatto = **placeholder da compilare** dall'utente.

## Task 2 — Firma di release (keystore) — DEVICE/BUILD
- `.gitignore`: `key.properties`, `*.jks`, `*.keystore` (segreti fuori dal repo).
- `android/key.properties.example`: template committato.
- `android/app/build.gradle.kts`: carica `key.properties` se presente → `signingConfigs.release`;
  il buildType `release` la usa, con **fallback al debug** se il file manca (il repo resta buildabile
  per chi non ha il keystore).
- Genero `android/owb-release.jks` + `android/key.properties` (gitignored) e verifico che l'APK di
  release sia firmato con la nuova chiave (`apksigner verify` / `keytool`).
- ⚠️ Il keystore è insostituibile per gli aggiornamenti su Play Store: **backup obbligatorio**.

## Constraints
`flutter analyze` pulito; suite headless verde. Nessun segreto committato.

## Self-Review
Privacy policy = bozza fedele con placeholder Titolare; firma = setup standard Flutter con fallback,
keystore generato e tenuto fuori dal versionamento.
