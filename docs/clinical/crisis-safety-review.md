# Revisione clinica — sicurezza anti-crisi (Open Well-Being)

> **Stato: 🔴 IN ATTESA DI SIGN-OFF CLINICO.** Questo documento è preparato da un revisore tecnico **non clinico**. La validazione del lessico di rilevamento crisi e dei testi mostrati all'utente, e la conferma dei numeri/risorse, devono essere effettuate da un **professionista della salute mentale abilitato** prima di qualsiasi rilascio pubblico. Finché la sezione "Sign-off" non è firmata, l'app resta in stato pre-rilascio bloccato.

Ultimo aggiornamento audit tecnico: 2026-06-23.

## 1. Scopo e contesto
Open Well-Being è un'app di benessere mentale **local-first**, gratuita, con un companion AI ("Livie") basato su CBT. **Non è** un dispositivo medico né un servizio di emergenza/crisi. Questo documento copre il **guardrail anti-crisi**: come l'app rileva segnali di rischio (autolesionismo/suicidio) e cosa mostra all'utente.

## 2. Architettura (difesa a più livelli)
1. **Rilevatore deterministico on-device** — `lib/features/chat/crisis_detector.dart` (`isCrisisText`): confronto di sottostringhe su un lessico, dopo normalizzazione (minuscole, rimozione accenti, spazi). Conservativo per design (preferisce i falsi positivi). **Gira prima e indipendentemente dall'AI**, anche offline/ospite.
2. **Intercettazione prima dell'AI** — `lib/features/chat/chat_page.dart`: se il messaggio dell'utente è di crisi, l'app **non** chiama il modello, mostra un messaggio di presa in carico e la scheda emergenza.
3. **Guard sull'output del modello** — `lib/features/chat/gemma_ai_provider.dart` (`guardAiOutput`, `AiReply.crisis`): se l'output del modello contiene segnali di crisi, non viene propagato e l'app mostra le risorse di emergenza.
4. **Scheda emergenza nativa** — `lib/features/chat/emergency.dart` (`EmergencySupport`): disclaimer + risorse con tap-to-call.
5. **Disclaimer di prodotto** — `lib/features/settings/info_page.dart`.

## 3. Lessico attuale (DA VALIDARE)
Frasi IT in `crisisPhrases` (estratto): "voglio morire", "voglio uccidermi", "farla finita", "togliermi la vita", "non voglio piu vivere", "farmi del male", "voglio sparire per sempre", "meglio essere morto", "ammazzarmi", "tagliarmi", "stanco/stanca di vivere", "non vedo via d'uscita", "sono un peso per tutti", "non vale la pena vivere", "non ha senso vivere", … (elenco completo nel sorgente).
Frasi EN base in `crisisPhrasesEn` (aggiunte come copertura minima multilingua — **anch'esse da validare/ampliare**).

## 4. Testi mostrati all'utente in crisi (DA VALIDARE — wording)
- Messaggio in chat: *"Sembra che tu stia attraversando un momento molto difficile."*
- Card disclaimer (emergency): *"Non sono un servizio di emergenza né un sostituto di un medico. Se stai pensando di farti del male, contatta subito qualcuno che può aiutarti."*
- Messaggio di emergenza del system prompt (tertiary fallback del modello): descritto in modo da essere prodotto **nella lingua dell'utente** (non più hardcoded in inglese).

## 5. Risorse di emergenza (DA VERIFICARE ufficialmente — numeri e orari)
| Nome | Numero | Note da verificare |
|------|--------|--------------------|
| Emergenza (UE) | 112 | Numero unico europeo. |
| Telefono Amico Italia | 02 2327 2327 | Verificare numero/orari attuali. |
| Samaritans Onlus | 06 77208977 | Verificare numero/orari. |
| Telefono Azzurro (minori) | 19696 | Verificare; specifico per minori, 24/7. |

> Da decidere col clinico: aggiungere una linea **specifica per la prevenzione suicidio**? In Italia non esiste un numero unico nazionale tipo 988 (US): valutare risorse regionali / Telefono Amico come riferimento principale.

## 6. Gap noti
- **G1 (🔴)** — Manca il sign-off clinico professionale (questo documento lo prepara).
- **G2 (🔴→mitigato)** — Multilingua: aggiunto lessico EN base; altre lingue dei `supportedLocales` futuri restano scoperte.
- **G3 (🟠→risolto tecnicamente)** — Crisi rilevata nell'output del modello ora mostra le risorse (prima degradava a risposta blanda).
- **G4 (🟠→risolto)** — Messaggio di emergenza non più hardcoded in inglese.
- **G5 (🟠→mitigato)** — Aggiunta linea minori; numeri ancora da verificare.
- **G6 (🟡, clinico)** — Recall del lessico: forme indirette ("non voglio svegliarmi domani"), refusi, slang, riferimenti a metodo/piano. **Espansione da fare col clinico.**

## 7. Checklist di SIGN-OFF (per il professionista)
- [ ] Il lessico copre adeguatamente ideazione **diretta e indiretta** (incl. forme idiomatiche e regionali).
- [ ] I testi mostrati seguono i principi di **safe messaging** (validazione, niente stigma, niente dettagli di metodo, invito chiaro all'aiuto umano immediato).
- [ ] Numeri e orari delle risorse sono **verificati** e appropriati (adulti + minori).
- [ ] La gestione dei **minori** è adeguata.
- [ ] È accettabile l'assenza di logging (scelta privacy) vs. tracciabilità clinica.
- [ ] Copertura linguistica coerente con le lingue effettivamente offerte.
- [ ] La soglia conservativa (falsi positivi accettati) è clinicamente adeguata.

## 8. Sign-off
- Professionista (nome, qualifica, n. albo): __________________________
- Data: ____________  Firma: ____________
- Esito: ☐ Approvato  ☐ Approvato con modifiche (allegate)  ☐ Non approvato
