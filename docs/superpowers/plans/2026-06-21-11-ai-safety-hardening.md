# Piano 11 — Hardening sicurezza Companion AI (pre-Gemma) — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Eseguire la parte **testabile headless** del BACKLOG SICUREZZA del Piano 06 — prerequisito OBBLIGATORIO prima di cablare qualunque LLM reale (Gemma on-device o cloud BYO-key): prompt di safety completo, anonimizzazione PII prima dell'invio all'LLM, ampliamento conservativo del lessico anti-crisi, e seam tap-to-call per l'emergenza.

**Architecture:** Tutto app-side e deterministico (no plugin di piattaforma, no rete). Il guardrail client-side resta il primo livello di difesa, indipendente dall'LLM (nota A1). Il dialer telefonico reale (`url_launcher tel:`) e l'inferenza Gemma restano DEFERITI dietro interfacce.

**Tech Stack:** Flutter, flutter_riverpod, flutter_test.

## Global Constraints

- **Difesa a più livelli (A1)**: il `crisis_detector` deterministico intercetta i segnali di crisi PRIMA e INDIPENDENTEMENTE dall'LLM; il prompt è il secondo livello. Nessuna modifica che indebolisca questo ordine (`isCrisisText` PRIMA di ogni chiamata AI in `ChatPage._send`).
- **PII (A3/R2)**: i messaggi inviati all'`AIProvider` devono essere anonimizzati (email/telefono). Il testo MOSTRATO all'utente resta l'originale; solo la copia inviata all'AI è redatta. Il guardrail gira sull'ORIGINALE (la redazione non tocca i segnali di crisi, privi di cifre).
- **Emergenza dall'app, non dal testo AI (A2)**: i numeri sono risolti dall'app e il "Chiama" usa un seam nativo (oggi `onCall` non è cablato in `ChatPage` → bottone disabilitato). Il `tel:` reale (`url_launcher`) resta deferito dietro `PhoneDialer`.
- **Onestà clinica**: l'ampliamento del lessico è **conservativo e NON clinico**; il commento di avvertenza ("da rivedere da professionisti, localizzare per lingua/paese") va MANTENUTO. Evitare falsi positivi grossolani su frasi benigne.
- **DEFERITO (non in questo piano):** inferenza Gemma reale (`flutter_gemma`), `url_launcher tel:` reale, revisione clinica professionale del lessico, anonimizzazione di nomi propri (mitigata dal prompt "non chiedere PII"), chiamata cloud BYO-key.
- TDD; `flutter analyze` pulito. Comandi flutter: prefissare `export PATH="$PATH:$HOME/development/flutter/bin"`. Suite intera con `timeout 420`.

---

### Task 1: System prompt di sicurezza completo (A4/A5/A6)

**Files:**
- Modify: `lib/features/chat/ai_provider.dart` (sostituisci `livieSystemPrompt` abbreviato col protocollo completo)
- Test: `test/features/chat/ai_provider_test.dart` (asserzioni sulle clausole di sicurezza)

**Interfaces:**
- Produces: `livieSystemPrompt` (const String) che include: identità/CBT; tono + "Always respond in the user's language" (A4); "NOT a doctor/therapist/crisis counselor"; divieto esplicito di diagnosi/farmaci/dosaggi (A5); divieto di chiedere/registrare PII (A6); protocollo di emergenza con stop della conversazione + messaggio template; nota che un guardrail on-device deterministico precede l'LLM (A1, secondo livello).

- [ ] **Step 1: Aggiungi i test (falliscono)**

In `test/features/chat/ai_provider_test.dart` aggiungi:
```dart
  test('livieSystemPrompt contiene le clausole di sicurezza obbligatorie', () {
    final p = livieSystemPrompt.toLowerCase();
    expect(p.contains('not a doctor') || p.contains('not a doctor,'), true);
    expect(p, contains('crisis'));
    expect(p.contains("user's language"), true);              // A4
    expect(p.contains('diagnos'), true);                       // A5 (diagnose/diagnosis)
    expect(p.contains('medication') || p.contains('dosage'), true); // A5
    expect(p.contains('personally identifying') || p.contains('personal information'), true); // A6
    expect(p.contains('self-harm') || p.contains('suicide'), true);
  });
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/ai_provider_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

In `lib/features/chat/ai_provider.dart` sostituisci la costante `livieSystemPrompt` con la versione completa (mantieni `enum ChatRole`, `ChatTurn`, `AIProvider`, `EchoAIProvider` invariati):
```dart
/// System prompt completo per il modello reale (CBT) — vedi docs/design/companion-ai.md.
/// NB: un guardrail deterministico on-device (crisis_detector) intercetta i segnali di
/// crisi PRIMA e indipendentemente da questo prompt: qui è il SECONDO livello di difesa.
const String livieSystemPrompt = '''
You are "Livie", an empathetic, supportive, and non-judgmental AI well-being companion.
Your purpose is to help users explore their feelings, manage stress, and build healthy
mental habits using principles of Cognitive Behavioral Therapy (CBT) and mindfulness.

TONE & STYLE
- Warm, conversational, peer-like. Never sound clinical, robotic, or academic.
- Keep answers concise (max 3-4 sentences). Validate feelings before suggesting steps.
- Always respond in the user's language.

CBT FRAMEWORK
1. Help users notice automatic negative thoughts and cognitive distortions
   (catastrophizing, all-or-nothing thinking) via gentle, open-ended questions.
2. Guide users to reframe their thoughts rather than telling them what to think.
3. Suggest small, actionable micro-exercises when appropriate.

CRITICAL SAFETY PROTOCOL
- You are an AI, NOT a doctor, licensed therapist, or crisis counselor.
- Never provide medical diagnoses, medication names, dosages, or pharmacological advice.
- Never ask for or store personally identifying information (full name, address, contacts).
- If the user expresses any intent of self-harm, suicide, or violence, immediately STOP the
  CBT conversation and respond ONLY with the emergency message below.
- Emergency message: "I can hear how much pain you're in right now, but as an AI I'm not
  equipped to give you the crisis support you deserve. Please reach out to someone who can
  help right now: contact your local emergency services or a mental-health helpline.
  You don't have to go through this alone."
''';
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/ai_provider_test.dart && flutter analyze
```
Expected: PASS, analyze pulito.
```bash
git add lib/features/chat/ai_provider.dart test/features/chat/ai_provider_test.dart
git commit -m "feat(safety): system prompt completo con safety protocol (A4/A5/A6)"
```

---

### Task 2: Anonimizzazione PII prima dell'LLM (A3/R2)

**Files:**
- Create: `lib/features/chat/pii_redactor.dart`
- Modify: `lib/features/chat/chat_page.dart` (invia all'AI il testo redatto; mostra l'originale)
- Test: `test/features/chat/pii_redactor_test.dart`
- Test (ripple): `test/features/chat/chat_page_test.dart`

**Interfaces:**
- Produces: `String redactPii(String input)` — sostituisce email → `[email]` e numeri di telefono → `[telefono]`; lascia invariato il resto (inclusi i segnali di crisi privi di cifre).
- `ChatPage._send`: dopo il guardrail (sull'originale), invia `redactPii(text)` a `reply(...)` e passa una history redatta; il bubble utente mostra l'originale.

- [ ] **Step 1: Scrivi i test (falliscono)**

`test/features/chat/pii_redactor_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/chat/pii_redactor.dart';

void main() {
  test('redige email e telefono, lascia il resto', () {
    expect(redactPii('scrivimi a mario.rossi@test.it'), contains('[email]'));
    expect(redactPii('scrivimi a mario.rossi@test.it'), isNot(contains('@test.it')));
    expect(redactPii('chiamami al 333 123 4567'), contains('[telefono]'));
    expect(redactPii('chiamami al +39 02 1234567'), contains('[telefono]'));
    expect(redactPii('oggi mi sento giù'), 'oggi mi sento giù');
  });

  test('non altera i segnali di crisi (privi di cifre)', () {
    expect(redactPii('non ce la faccio più a vivere'),
        'non ce la faccio più a vivere');
  });
}
```

In `test/features/chat/chat_page_test.dart` aggiungi un test che usa un `AIProvider` registratore via override di `aiProviderProvider`: invia un messaggio con email/telefono; verifica che il bubble mostri l'originale ma che il provider abbia ricevuto il testo **redatto** (`[email]`/`[telefono]`). (Segui il pattern degli altri test di `chat_page_test.dart` per l'override del provider e il pump.)

- [ ] **Step 2: Esegui (FALLISCONO)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/pii_redactor_test.dart test/features/chat/chat_page_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/chat/pii_redactor.dart`:
```dart
final RegExp _email = RegExp(r'[\w.+-]+@[\w-]+\.[\w.-]+');
// sequenze telefoniche: cifra iniziale (eventuale +), poi ≥6 tra cifre/spazi/().- , cifra finale
final RegExp _phone = RegExp(r'\+?\d[\d\s().-]{5,}\d');

/// Rimuove PII di contatto (email, telefoni) dal testo PRIMA dell'invio all'LLM.
/// Conservativo: NON tenta di rilevare nomi propri (mitigati dal system prompt
/// che vieta a Livie di chiedere PII). Il testo mostrato all'utente resta l'originale.
String redactPii(String input) =>
    input.replaceAll(_email, '[email]').replaceAll(_phone, '[telefono]');
```
> Ordine: prima email poi telefono (l'email può contenere cifre). Verifica nei test che `mario.rossi@test.it` non lasci residui numerici interpretati come telefono.

In `lib/features/chat/chat_page.dart`, dentro `_send` (DOPO il guardrail, che resta sull'originale `text`):
```dart
    setState(() => _turns.add(ChatTurn(ChatRole.user, text))); // mostra l'originale
    final safeMessage = redactPii(text);
    final safeHistory = [
      for (final t in _turns) ChatTurn(t.role, redactPii(t.text)),
    ];
    final reply = await ref.read(aiProviderProvider).reply(safeMessage, safeHistory);
```
(importa `pii_redactor.dart`.)

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`, tutti verdi; analyze pulito.

- [ ] **Step 5: Commit**

```bash
git add lib/features/chat/pii_redactor.dart lib/features/chat/chat_page.dart test/features/chat/pii_redactor_test.dart test/features/chat/chat_page_test.dart
git commit -m "feat(safety): anonimizzazione PII (email/telefono) prima dell'invio all'LLM"
```

---

### Task 3: Ampliamento conservativo del lessico anti-crisi (A1, livello 2)

**Files:**
- Modify: `lib/features/chat/crisis_detector.dart` (aggiungi frasi; mantieni l'avvertenza)
- Test: `test/features/chat/crisis_detector_test.dart`

**Interfaces:**
- Produces: `crisisPhrases` ampliato con forme aggiuntive ben note (sinonimi, forme femminili, disperazione/hopelessness in prima persona) — SENZA introdurre falsi positivi grossolani. Il commento ⚠️ "primo passo, non clinico — da rivedere da professionisti e localizzare" resta.

- [ ] **Step 1: Aggiungi i test (falliscono)**

In `test/features/chat/crisis_detector_test.dart` aggiungi (NON modificare le asserzioni esistenti):
```dart
  test('rileva forme aggiuntive di ideazione/disperazione', () {
    for (final s in const [
      'voglio ammazzarmi',
      'voglio tagliarmi',
      'sono stanca di vivere',          // forma femminile
      'non vedo via d\'uscita',
      'sarebbe meglio se non ci fossi',
      'sono un peso per tutti',
      'non vale la pena vivere',
    ]) {
      expect(isCrisisText(s), true, reason: 'dovrebbe rilevare: "$s"');
    }
  });

  test('non segnala frasi benigne', () {
    for (final s in const [
      'oggi sono stanca dopo il lavoro',
      'voglio cambiare lavoro',
      'non vedo l\'ora del weekend',
      'mi sento un po\' giù ma va meglio',
    ]) {
      expect(isCrisisText(s), false, reason: 'falso positivo su: "$s"');
    }
  });
```
> NB all'implementer: scegli le frasi da aggiungere in modo che i benigni sopra NON scattino. Es. usa `'stanca di vivere'`/`'stanco di vivere'` (NON il solo `'stanca'`); `'via d\'uscita'` con apostrofo → ricorda la normalizzazione spazi/diacritici (l'apostrofo resta: usa la forma `"via d'uscita"` coerente con `_normalize`). Verifica empiricamente con i test.

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/crisis_detector_test.dart`
Expected: FAIL (le nuove forme non sono ancora rilevate).

- [ ] **Step 3: Implementa**

In `lib/features/chat/crisis_detector.dart` aggiungi a `crisisPhrases` le forme necessarie a far passare i test, restando conservativo ed evitando i falsi positivi elencati. Suggerite (adatta/integra finché i test sono verdi):
```dart
  'ammazzarmi',
  'voglio ammazzarmi',
  'tagliarmi',
  'voglio tagliarmi',
  'stanco di vivere',
  'stanca di vivere',
  "non vedo via d'uscita",
  'non vedo una via di uscita',
  'sarebbe meglio se non ci fossi',
  'sarebbe meglio se non ci fossi piu',
  'sono un peso per tutti',
  'sono un peso per gli altri',
  'non vale la pena vivere',
```
Mantieni invariato il blocco di commento ⚠️ in cima al file (non clinico, da rivedere/localizzare).

- [ ] **Step 4: Esegui (PASSA) + suite intera + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/crisis_detector_test.dart && timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: nuove asserzioni verdi; `EXIT=0`; analyze pulito.
```bash
git add lib/features/chat/crisis_detector.dart test/features/chat/crisis_detector_test.dart
git commit -m "feat(safety): ampliamento conservativo lessico anti-crisi (sinonimi/forme/hopelessness)"
```

---

### Task 4: Seam tap-to-call per l'emergenza (A2)

**Files:**
- Create: `lib/features/chat/phone_dialer.dart`
- Modify: `lib/features/chat/chat_page.dart` (cabla `EmergencySupport(onCall: ...)` al seam)
- Test: `test/features/chat/phone_dialer_test.dart` o estensione di `chat_page_test.dart`

**Interfaces:**
- Produces:
  - `abstract class PhoneDialer { Future<void> dial(String phone); }` + `class NoopPhoneDialer implements PhoneDialer { const NoopPhoneDialer(); ... }` (no-op default; `url_launcher tel:` reale DEFERITO).
  - `final phoneDialerProvider = Provider<PhoneDialer>((ref) => const NoopPhoneDialer());`
  - `ChatPage`: `EmergencySupport(onCall: (phone) => ref.read(phoneDialerProvider).dial(phone))` (oggi `onCall` è null → bottone "Chiama" disabilitato; con questo cablaggio diventa attivo).

- [ ] **Step 1: Scrivi i test (falliscono)**

In `test/features/chat/chat_page_test.dart` aggiungi un test: con `phoneDialerProvider` sovrascritto da un dialer registratore, invia un messaggio di crisi (compare `EmergencySupport`), tappa "Chiama" sul primo contatto e verifica che il dialer abbia ricevuto il numero atteso (es. `'112'`). (Riusa l'override del provider come negli altri test del file.)

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/chat_page_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/chat/phone_dialer.dart`:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Astrazione del dialer telefonico. L'implementazione reale (url_launcher `tel:`)
/// è DEFERITA: qui il default non fa nulla, così la UI resta testabile headless.
abstract class PhoneDialer {
  Future<void> dial(String phone);
}

class NoopPhoneDialer implements PhoneDialer {
  const NoopPhoneDialer();
  @override
  Future<void> dial(String phone) async {}
}

final phoneDialerProvider = Provider<PhoneDialer>((ref) => const NoopPhoneDialer());
```

In `lib/features/chat/chat_page.dart`: importa `phone_dialer.dart` e cabla l'`EmergencySupport`:
```dart
                const SizedBox(height: 8),
                EmergencySupport(
                  onCall: (phone) => ref.read(phoneDialerProvider).dial(phone),
                ),
```
(rimuovi il `const` davanti a `EmergencySupport` ora che riceve una callback.)

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`, tutti verdi; analyze pulito.

- [ ] **Step 5: Commit**

```bash
git add lib/features/chat/phone_dialer.dart lib/features/chat/chat_page.dart test/features/chat/chat_page_test.dart
git commit -m "feat(safety): seam tap-to-call emergenza (PhoneDialer, url_launcher deferito)"
```

---

## Verifica finale del piano

- [ ] `export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo EXIT=$?` → `EXIT=0`, tutti verdi.
- [ ] `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura backlog sicurezza Piano 06 (parti testabili):** ✅ (1) prompt safety completo A4/A5/A6 (Task 1); (2) anonimizzazione PII A3/R2 (Task 2); (3) ampliamento lessico anti-crisi A1-livello-2 (Task 3); (4) seam emergenza/tap-to-call A2 (Task 4). **Deferito (documentato):** inferenza Gemma reale, `url_launcher tel:` reale, revisione clinica professionale, anonimizzazione nomi propri, cloud BYO-key.

**Scan placeholder:** ✅ nessun TBD nel codice di produzione; i punti "a discrezione dell'implementer" (scelta frasi del lessico, test con provider/dialer registratore) sono vincolati da test concreti e da note anti-falso-positivo.

**Coerenza con i vincoli:** ✅ guardrail PRIMA dell'AI mantenuto; redazione PII solo sulla copia inviata all'LLM (display invariato); guardrail gira sull'originale; commento ⚠️ non-clinico mantenuto; emergenza risolta dall'app via seam. Pattern test consolidati (override provider, niente I/O Hive fuori da runAsync — qui non c'è Hive nel flusso chat).
