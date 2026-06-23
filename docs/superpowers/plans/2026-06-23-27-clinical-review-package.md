# Piano 27 — Pacchetto revisione clinica anti-crisi + fix tecnici sicuri

> Il sign-off clinico è di un PROFESSIONISTA abilitato. Qui: (a) documento di revisione per il clinico, (b) fix che NON richiedono giudizio clinico, in TDD.

**Goal:** Preparare la revisione clinica (🔴 bloccante pre-rilascio) e chiudere i gap tecnici sicuri individuati nell'audit.

## Task 1 — Documento di revisione clinica (no code)
`docs/clinical/crisis-safety-review.md`: architettura difesa-a-livelli, lessico attuale, testi di crisi, numeri, gap noti, e **checklist di sign-off** per il professionista (cosa validare: completezza lessico, wording secondo safe-messaging, numeri/orari, minori, escalation, multilingua).

## Task 2 — Lessico EN base (G2) — HEADLESS TDD
`crisis_detector.dart`: `crisisPhrasesEn` + `isCrisisText` controlla IT **e** EN (l'i18n è avviato; il modello risponde nella lingua dell'utente). Marcato "da validare clinicamente".

## Task 3 — Output-guard fa fallire in sicurezza verso le risorse (G3) — HEADLESS TDD
Tipo risultato `AiReply { text, crisis }`. `AIProvider.reply -> Future<AiReply>`. `GemmaAIProvider`: `crisis = isCrisisText(raw)`; `guardAiOutput` resta `String->String`. `EchoAIProvider`: `crisis:false`. `chat_page`: se `reply.crisis` → mostra la scheda emergenza (non solo risposta blanda).

## Task 4 — Risorsa per minori (G5) — HEADLESS TDD
`emergency.dart`: aggiungere **Telefono Azzurro 19696** (minori). Tutti i numeri restano "da verificare" (checklist).

## Task 5 — Localizzazione messaggio di emergenza nel prompt (G4)
`ai_provider.dart` `livieSystemPrompt`: il messaggio di emergenza non è hardcoded in inglese ma **descritto** così il modello lo produce nella lingua dell'utente.

## Constraints
`flutter analyze` pulito; suite headless verde. Ogni modifica al lessico/testi clinici porta un commento "DA VALIDARE — revisione clinica".

## Self-Review
Chiude G2/G3/G4/G5 (tecnici). G1 (sign-off) e G6 (espansione lessico clinica) restano al professionista, con materiale pronto.
