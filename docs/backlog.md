# Backlog & stato funzionalità — Open Well-Being

> Aggiornato al 2026-06-21 (dopo merge PR #13 — Gemma on-device).
> Legenda: ✅ fatto · 🟡 parziale · ⛔️ mancante · 🔵 deferito (plugin/piattaforma, dietro interfaccia) · 🔴 bloccante pre-rilascio

Stato sintetico: **13 piani completati** (01-12 + 13 Gemma). L'app gira su Android (Pixel 7a)
con chat AI on-device reale. Restano gap di spec, wiring di piattaforma e lavori pre-rilascio.

---

## A. Funzionalità da spec — IMPLEMENTATE ✅

- Onboarding: Benvenuto + Scelta obiettivi (passi 1-2 di §3).
- Home: Mood check-in (5 stati), tagging trigger, diario libero (journaling).
- Habit tracker illimitato (creazione/spunta/streak con grazia fino a ieri).
- Chat Companion CBT con **Gemma 3 1B on-device** (reale, verificato sul Pixel).
- Guardrail anti-crisi deterministico + schermata emergenza (REQUISITO CRITICO §4).
- Anonimizzazione PII prima dell'invio all'LLM (§6).
- Libreria: micro-learning (catalogo articoli + suggerimento giornaliero + lettore).
- Statistiche: serie umore, streak, contatore check-in, correlazioni mood↔abitudini.
- Impostazioni/Profilo, "Info sul Progetto", export+cancellazione dati.
- Crittografia a riposo AES-256 (Hive cifrato) (§6).
- Frontend Flutter, storage Hive local-first (§5).

---

## B. Funzionalità da spec — MANCANTI o PARZIALI

- ⛔️ **Account opzionale (login Google/Apple)** — oggi **solo modalità ospite**. Spec §3.3:
  account *opzionale* solo per sync multi-dispositivo. Da implementare (o confermare come
  fuori scope per la v1 local-first).
- ⛔️ **Sync/backup cloud opzionale (Supabase/Firebase free)** — §5. Non implementato; legato
  all'account. Richiede anche crittografia in transito (HTTPS/TLS) per i dati sincronizzati (§6).
- 🟡 **Audio player / Soundscapes** — architettura pronta (AudioBackend, SoundscapeList,
  MiniPlayer) ma **riproduzione reale assente** (vedi C). Manca background + lock-screen (§4 Tab 3).
- 🟡 **Promemoria abitudini (notifiche push locali)** — interfaccia pronta
  (NotificationScheduler), **plugin reale non cablato** (vedi C). §4 Tab 1.
- 🟡 **Calendario umore "Anno"** — vista settimane/mesi ok; aggregazione 365 giorni da fare. §4 Tab 4.
- 🟡 **Correlazioni trigger↔umore** — l'insight engine correla mood↔abitudini; le analitiche
  **trigger↔umore** (es. "80% dei giorni 'No' con sonno insufficiente") non sono esposte
  (trigger ora catturabili → sbloccato). §4 Tab 4.
- 🟡 **"Rimando a esercizi pratici dell'app"** nella chat — le risposte sono CBT ma non
  collegano esercizi/contenuti concreti dell'app. §4 Tab 2.
- 🟡 **UI frequenza custom abitudini** — il modello la supporta, manca l'esposizione in UI.
- 🟡 **Learn in "ascolto" (3-5 min)** — articoli in lettura; narrazione audio non prevista nel bundle attuale.

---

## C. Wiring di piattaforma — DEFERITI 🔵 (device-only, dietro interfaccia)

- 🔵 **Gemma — miglioramenti**: salire a **Gemma 4 E2B** per qualità (solo URL/filename);
  streaming token, mapping ChatTurn→Message rifinito, `maxOutputTokens`.
- 🔵 **Notifiche reali** — `flutter_local_notifications` dietro `NotificationScheduler` (promemoria abitudini).
- 🔵 **Audio reale** — `just_audio`/`audio_service` + file CC0 nel bundle + background/lock-screen.
- 🔵 **Tap-to-call emergenza** — `url_launcher tel:` reale dietro `PhoneDialer` (oggi no-op);
  + verifica/localizzazione dei numeri di emergenza (oggi default Italia, da validare).
- 🔵 **BYO-key cloud** — preferenza + consenso già in UI; mancano input chiave, **storage sicuro**
  (keystore/keychain), chiamata cloud reale e cablaggio di `aiProviderProvider` alla preferenza.
- 🔵 **Export "verso file"/condivisione** — oggi l'export mostra il JSON in un dialog; manca save/share nativo.

---

## D. Debiti tecnici & qualità

- 🔴 **SIGN-OFF clinico professionale** del lessico anti-crisi + testi (G1) — vincolante prima del
  rilascio. Pacchetto pronto: `docs/clinical/crisis-safety-review.md` (audit + checklist + sign-off).
  Col clinico resta l'espansione del lessico (G6: forme indirette/refusi/slang/metodo) e la verifica numeri.
- ✅ (Piano 27) Lessico EN base (G2), output-guard che mostra le risorse su crisi nell'output (G3),
  messaggio di emergenza del prompt nella lingua dell'utente (G4), risorsa minori Telefono Azzurro (G5).
- 🟡 Qualità 1B limitata (non sempre segue "sei Eliza") → mitigabile con modello più grande.
- 🟡 Minor: `Colors.red` → `colorScheme.error` nel tile "Cancella dati"; `delay(1000ms)` nel
  test delete da sostituire con attesa su condizione; pulsante **stop** nel MiniPlayer.
- 🟡 Refresh reattivo: pagine usano `refreshTickProvider`; verificare nessun caso scoperto.

---

## E. Pre-rilascio / produzione

- ⛔️ **Internazionalizzazione (i18n)** — stringhe hardcoded in italiano; spec cita anche CCPA/USA → serve EN.
- ⛔️ **Privacy policy** + dichiarazione trattamento dati (GDPR/CCPA, §6) — testo + link in app.
- ⛔️ **Asset di rilascio**: icona app, nome visualizzato (oggi "open_well_being"), splash, screenshot store.
- ⛔️ **Build di release firmata** (Android keystore; eventuale iOS signing) + setup store.
- ⛔️ **Verifica su iOS** — finora testato solo su Android (Pixel 7a). Podfile/entitlements per flutter_gemma su iOS.
- 🟡 **Accessibilità** (WCAG, "riduci movimento", colore non unico segnale) — da audit (analisi U4-U6).
- 🟡 **Test su più dispositivi / RAM diverse** (il modello on-device varia per hardware).

---

## Ordine suggerito alla ripresa

1. **Qualità AI**: bump a Gemma 4 E2B (rapido, alto impatto percepito).
2. **Wins di piattaforma testabili sul device**: notifiche reali, tap-to-call, audio.
3. **Account + sync cloud opzionale** (decisione di prodotto: serve per la v1 o resta post-v1?).
4. **Trigger↔umore analytics** + grafico "Anno".
5. **Pre-rilascio**: i18n, privacy policy, asset, revisione clinica (🔴), build firmata.
