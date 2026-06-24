# Design — Wizard profilo utente + personalizzazione Eliza

_2026-06-24 · approvato in brainstorming_

## Obiettivo
Un wizard iniziale, **non invasivo**, che raccoglie pochi dati personali — **nome, cognome,
data di nascita, pronome, occupazione** — salvati **solo in locale** (Hive cifrato). Eliza usa
questi dati per rivolgersi all'utente per nome, con il pronome/accordo corretto, e per conoscere
occupazione e compleanno come contesto.

## Decisioni (dal brainstorming)
- **Privacy:** dati salvati solo in locale; aggiornare privacy policy + pagina in-app + claim
  ("raccogliamo alcuni dati che fornisci, ma restano sul dispositivo"). Eliza gira on-device:
  nessun invio a server.
- **Obbligatorietà:** tutti i campi **facoltativi**, intero step **saltabile**; modificabili dopo
  nel Profilo. Eliza personalizza solo coi campi presenti.
- **Compleanno:** **passivo** — Eliza lo conosce come contesto (può menzionarlo se pertinente),
  nessun comportamento speciale nel giorno, nessun banner/notifica.
- **Pronome:** scelta `lui` / `lei` / `neutro` / `nonSpecificato` → guida l'accordo grammaticale IT.
- **Occupazione:** testo libero.

## Architettura (approccio A)
1. **Dati** — estendere `UserProfile` (`lib/domain/models/user_profile.dart`):
   - nuovi campi opzionali: `String? firstName`, `String? lastName`, `DateTime? birthDate`,
     `Pronoun pronoun` (default `nonSpecificato`), `String? occupation`.
   - nuovo enum `Pronoun { lui, lei, neutro, nonSpecificato }`.
   - `toJson`/`fromJson` retro-compatibili (campi mancanti → null / default); bump `kSchemaVersion`.
   - `copyWith` esteso. Nessun nuovo box: i dati stanno nel profilo esistente.
2. **Contesto Eliza** — funzione pura `buildUserContext(UserProfile, {DateTime now}) -> String`
   (`lib/features/chat/user_context.dart`): genera un blocco con **solo i campi presenti**, es.
   ```
   CONTESTO UTENTE (la persona con cui parli):
   - Nome: Marco (rivolgiti per nome)
   - Accordo grammaticale: maschile (es. "sei stanco")
   - Occupazione: insegnante
   - Compleanno: 12 marzo
   ```
   (`neutro`→linguaggio inclusivo; `nonSpecificato`/assenti → riga omessa.) Stringa vuota se nessun dato.
3. **Iniezione** — `AIProvider.reply(userMessage, history, {String? userContext})`:
   `GemmaAIProvider` costruisce `system = elizaSystemPrompt + userContext`. `chat_page` carica il
   profilo, calcola `buildUserContext`, lo passa. `EchoAIProvider` ignora il parametro.
   Ritocco la clausola safety del prompt: da *"never store PII"* a *"non chiedere nuovi contatti
   (indirizzo, telefono, email); conosci già nome/pronome dal profilo, usali con naturalezza"*.
4. **Wizard** — nuovo step in `OnboardingFlow`, **dopo Benvenuto, prima di Obiettivi**: form con i
   5 campi (pronome a chip, data via `showDatePicker`, resto `TextField`), bottoni **Salta** e
   **Continua**, nota sulla privacy locale. Salva nel profilo via `copyWith`.
5. **Profilo modificabile** — pagina `ProfilePage` (da Impostazioni) con lo stesso form, per
   modificare i dati in seguito.
6. **Privacy** — aggiornare `docs/legal/privacy-policy.md`, le chiavi `priv*`/`info*` (pagina in-app
   + InfoPage) per riflettere la raccolta locale di dati personali.

## i18n
Nuove chiavi ARB IT/EN per: etichette form (Nome, Cognome, Data di nascita, Pronome, Occupazione),
opzioni pronome, Salta, nota privacy wizard, titolo Profilo, testi privacy aggiornati.

## Test
- `UserProfile`: round-trip JSON con/ senza nuovi campi (retro-compat); `copyWith`.
- `buildUserContext`: tutti i campi; sottoinsiemi; nessun dato → vuoto; mapping pronome→accordo.
- `GemmaAIProvider`: il `system` passato all'engine contiene il `userContext`.
- Wizard: salva i campi; **Salta** procede senza salvare; data/pronome.
- `ProfilePage`: precompila e salva le modifiche.
- Suite headless verde, `flutter analyze` pulito.

## Fuori scope (YAGNI)
Auguri attivi/banner compleanno; box separato; sync; campi aggiuntivi. Possibile follow-up.
