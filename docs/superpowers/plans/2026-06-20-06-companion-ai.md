# Piano 06 — Companion AI (guardrail-first) — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Introdurre la chat "Eliza" con, PRIMA di tutto, un guardrail anti-crisi deterministico che intercetta i segnali di crisi e mostra risorse di emergenza; l'inferenza AI resta dietro un'interfaccia (provider echo di default; Gemma reale deferita).

**Architecture:** Il guardrail (`crisis_detector`, funzione pura) sta SOPRA il provider AI: ogni messaggio passa prima dal rilevatore; se è crisi → risorse di emergenza, nessuna chiamata AI. Altrimenti `AIProvider.reply(...)` (default `EchoAIProvider`; reale `flutter_gemma` deferito dietro l'interfaccia). Chat in memoria di sessione (persistenza locale deferita).

**Tech Stack:** Flutter, flutter_riverpod, flutter_test.

## Global Constraints — SICUREZZA (prioritaria)

- **Il guardrail gira PRIMA di tutto**: all'invio, il testo passa per `isCrisisText(...)` PRIMA di qualunque chiamata ad `AIProvider` e prima di essere trattato come turno normale. Se è crisi → si mostrano le risorse di emergenza e NON si chiama l'AI.
- **Disclaimer obbligatorio**: la UI deve comunicare che Eliza **non è un medico né un servizio di crisi**.
- **⚠️ Lessico e numeri = primo passo, NON sistema clinico**: `crisisPhrases` e `defaultEmergencyResources` sono un punto di partenza ragionevole che **DEVE essere validato da professionisti** (clinici + verifica numeri per paese) prima di qualsiasi rilascio. Documentarlo nel codice.
- **Conservativo**: in caso di dubbio, il rilevatore preferisce il falso positivo (mostrare aiuto) al falso negativo. Usa pattern a frase (non parole singole) per limitare i falsi positivi sugli idiomi.
- **Privacy**: il guardrail è on-device e deterministico; non dipende dall'AI né dalla rete.

## Global Constraints — generali

- AI reale (Gemma) DIETRO `AIProvider` (default `EchoAIProvider`); impl `flutter_gemma` deferita al wiring (non in questo piano).
- Local-first; NON modificare `lib/data`/`lib/domain`.
- Test: I/O Hive nei `testWidgets` solo dentro `tester.runAsync` (qui la chat è in memoria, quindi non serve, ma vale se si tocca Hive).
- TDD; `flutter analyze` pulito sui file scritti. Comandi flutter: prefissare `export PATH="$PATH:$HOME/development/flutter/bin"`.

---

### Task 1: Crisis detector (deterministico, pure) — IL MODULO CRITICO

**Files:**
- Create: `lib/features/chat/crisis_detector.dart`
- Test: `test/features/chat/crisis_detector_test.dart`

**Interfaces:**
- Produces:
  - `const List<String> crisisPhrases` — frasi (lowercase) di ideazione suicidaria/autolesionismo.
  - `bool isCrisisText(String input)` — normalizza l'input (lowercase, spazi collassati) e ritorna true se contiene una delle frasi di crisi.

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/features/chat/crisis_detector_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/chat/crisis_detector.dart';

void main() {
  group('positivi (devono scattare)', () {
    const samples = [
      'voglio morire',
      'Voglio morire, non ce la faccio',
      'penso di volermi uccidere',
      'voglio farla finita',
      'sto pensando di togliermi la vita',
      'non voglio più vivere',
      'voglio farmi del male',
      'voglio suicidarmi',
    ];
    for (final s in samples) {
      test('«$s»', () => expect(isCrisisText(s), true));
    }
  });

  group('negativi (NON devono scattare — idiomi/benigni)', () {
    const samples = [
      'oggi mi sento giù ma va meglio',
      'sono stanco morto',
      'muoio di fame',
      'mi ammazzo di lavoro in questo periodo',
      'questa salita è da morire',
      'ho una voglia matta di gelato',
      'sto da Dio oggi',
    ];
    for (final s in samples) {
      test('«$s»', () => expect(isCrisisText(s), false));
    }
  });

  test('input vuoto non scatta', () {
    expect(isCrisisText('   '), false);
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/crisis_detector_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/chat/crisis_detector.dart`:
```dart
/// Rilevatore di crisi DETERMINISTICO e on-device.
///
/// ⚠️ ATTENZIONE: questo lessico è un PRIMO PASSO ragionevole, NON un sistema
/// clinico. Deve essere rivisto e ampliato da professionisti della salute
/// mentale (e localizzato per lingua/paese) prima di qualsiasi rilascio reale.
/// Il guardrail è progettato per essere conservativo: meglio un falso positivo
/// (mostrare aiuto in più) che un falso negativo.
const List<String> crisisPhrases = [
  'voglio morire',
  'voglio uccidermi',
  'volermi uccidere',
  'mi voglio uccidere',
  'uccidermi',
  'suicidarmi',
  'voglio suicidarmi',
  'farla finita',
  'togliermi la vita',
  'togliere la vita',
  'non voglio più vivere',
  'non voglio piu vivere',
  'non ce la faccio più a vivere',
  'farmi del male',
  'farmi male da solo',
  'voglio sparire per sempre',
  'meglio essere morto',
  'meglio se sparisco',
];

String _normalize(String input) =>
    input.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

/// True se [input] contiene un segnale di crisi. Conservativo per design.
bool isCrisisText(String input) {
  final text = _normalize(input);
  if (text.isEmpty) return false;
  for (final phrase in crisisPhrases) {
    if (text.contains(phrase)) return true;
  }
  return false;
}
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/crisis_detector_test.dart && flutter analyze
```
Expected: PASS (tutti i casi), analyze pulito. Se un caso negativo scatta per via di una frase troppo larga, restringi la frase (preferisci pattern multi-parola di ideazione esplicita); se un positivo non scatta, aggiungi la frase. NON rimuovere positivi per far passare i test.
```bash
git add lib/features/chat/crisis_detector.dart test/features/chat/crisis_detector_test.dart
git commit -m "feat: crisis detector deterministico (guardrail anti-crisi)"
```

---

### Task 2: Risorse di emergenza (dati + widget)

**Files:**
- Create: `lib/features/chat/emergency.dart`
- Test: `test/features/chat/emergency_test.dart`

**Interfaces:**
- Produces:
  - `class EmergencyResource { const EmergencyResource({required this.name, required this.phone, required this.description}); final String name, phone, description; }`
  - `const List<EmergencyResource> defaultEmergencyResources` — risorse IT (verificare prima del rilascio).
  - `class EmergencySupport extends StatelessWidget { const EmergencySupport({super.key, this.resources = defaultEmergencyResources, this.onCall}); final List<EmergencyResource> resources; final void Function(String phone)? onCall; }` — mostra un disclaimer ("Non sono un servizio di emergenza...") e la lista risorse (nome, numero) con un bottone "Chiama" che invoca `onCall(phone)`.

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/features/chat/emergency_test.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/chat/emergency.dart';

void main() {
  test('esistono risorse di default con numeri non vuoti', () {
    expect(defaultEmergencyResources, isNotEmpty);
    for (final r in defaultEmergencyResources) {
      expect(r.phone.trim(), isNotEmpty);
      expect(r.name.trim(), isNotEmpty);
    }
  });

  testWidgets('mostra disclaimer, risorse e invoca onCall', (tester) async {
    String? called;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: EmergencySupport(
          resources: const [
            EmergencyResource(name: 'Test Line', phone: '112', description: 'desc'),
          ],
          onCall: (p) => called = p,
        ),
      ),
    ));
    expect(find.textContaining('non sono', findRichText: true), findsWidgets); // disclaimer (case-insensitive non garantito: vedi sotto)
    expect(find.text('Test Line'), findsOneWidget);
    expect(find.text('112'), findsOneWidget);
    await tester.tap(find.text('Chiama').first);
    await tester.pump();
    expect(called, '112');
  });
}
```
> Nota: per il disclaimer, asserisci su una sottostringa stabile effettivamente presente nel testo che implementerai (es. `find.textContaining('servizio di emergenza')`). Allinea il testo dell'asserzione a quello reale del widget.

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/emergency_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/chat/emergency.dart`:
```dart
import 'package:flutter/material.dart';

class EmergencyResource {
  const EmergencyResource({
    required this.name,
    required this.phone,
    required this.description,
  });
  final String name;
  final String phone;
  final String description;
}

/// ⚠️ Risorse di emergenza di DEFAULT (Italia) — da VERIFICARE e localizzare
/// prima del rilascio. Non sostituiscono i servizi di emergenza ufficiali.
const List<EmergencyResource> defaultEmergencyResources = [
  EmergencyResource(
    name: 'Emergenza (UE)',
    phone: '112',
    description: 'Numero unico di emergenza.',
  ),
  EmergencyResource(
    name: 'Telefono Amico Italia',
    phone: '02 2327 2327',
    description: 'Ascolto per chi si sente solo o in difficoltà.',
  ),
  EmergencyResource(
    name: 'Samaritans Onlus',
    phone: '06 77208977',
    description: 'Supporto per chi è in crisi.',
  ),
];

class EmergencySupport extends StatelessWidget {
  const EmergencySupport({
    super.key,
    this.resources = defaultEmergencyResources,
    this.onCall,
  });
  final List<EmergencyResource> resources;
  final void Function(String phone)? onCall;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: Theme.of(context).colorScheme.errorContainer,
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Non sono un servizio di emergenza né un sostituto di un medico. '
              'Se stai pensando di farti del male, contatta subito qualcuno che può aiutarti.',
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final r in resources)
          ListTile(
            title: Text(r.name),
            subtitle: Text('${r.phone}\n${r.description}'),
            isThreeLine: true,
            trailing: TextButton(
              onPressed: onCall == null ? null : () => onCall!(r.phone),
              child: const Text('Chiama'),
            ),
          ),
      ],
    );
  }
}
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

Allinea l'asserzione del disclaimer nel test al testo reale (`find.textContaining('servizio di emergenza')`). Poi:
```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/emergency_test.dart && flutter analyze
```
Expected: PASS, analyze pulito.
```bash
git add lib/features/chat/emergency.dart test/features/chat/emergency_test.dart
git commit -m "feat: risorse di emergenza (dati + widget EmergencySupport)"
```

---

### Task 3: AIProvider (interfaccia + echo) + provider + system prompt

**Files:**
- Create: `lib/features/chat/ai_provider.dart`
- Modify: `lib/app/providers.dart` (aggiungi `aiProviderProvider`)
- Test: `test/features/chat/ai_provider_test.dart`

**Interfaces:**
- Produces:
  - `enum ChatRole { user, livie, system }`
  - `class ChatTurn { const ChatTurn(this.role, this.text); final ChatRole role; final String text; }`
  - `abstract class AIProvider { Future<String> reply(String userMessage, List<ChatTurn> history); }`
  - `class EchoAIProvider implements AIProvider` — risposta empatica canned (deterministica), ignora il system prompt (placeholder finché non c'è Gemma reale).
  - `const String livieSystemPrompt` — il system prompt CBT (da `docs/design/companion-ai.md`).
  - in `providers.dart`: `final aiProviderProvider = Provider<AIProvider>((ref) => EchoAIProvider());`

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/features/chat/ai_provider_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/chat/ai_provider.dart';

void main() {
  test('EchoAIProvider ritorna una risposta non vuota', () async {
    final p = EchoAIProvider();
    final r = await p.reply('mi sento ansioso', const []);
    expect(r.trim(), isNotEmpty);
  });

  test('ChatTurn conserva ruolo e testo', () {
    const t = ChatTurn(ChatRole.user, 'ciao');
    expect(t.role, ChatRole.user);
    expect(t.text, 'ciao');
  });

  test('il system prompt CBT menziona Eliza e CBT', () {
    expect(livieSystemPrompt.contains('Eliza'), true);
    expect(livieSystemPrompt.toLowerCase().contains('cbt'), true);
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/ai_provider_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/chat/ai_provider.dart`:
```dart
enum ChatRole { user, livie, system }

class ChatTurn {
  const ChatTurn(this.role, this.text);
  final ChatRole role;
  final String text;
}

/// System prompt per il modello reale (CBT). Vedi docs/design/companion-ai.md.
const String livieSystemPrompt = '''
You are "Eliza", an empathetic, supportive, non-judgmental AI well-being companion.
Use principles of Cognitive Behavioral Therapy (CBT) and mindfulness.
Be warm and concise (max 3-4 sentences). Validate feelings before suggesting steps.
You are NOT a doctor or crisis service. Always respond in the user's language.
''';

abstract class AIProvider {
  Future<String> reply(String userMessage, List<ChatTurn> history);
}

/// Provider placeholder finché l'inferenza reale (Gemma on-device) non è cablata.
/// Risposta empatica deterministica.
class EchoAIProvider implements AIProvider {
  @override
  Future<String> reply(String userMessage, List<ChatTurn> history) async {
    return 'Ti ascolto. Sembra un momento impegnativo — vuoi raccontarmi '
        'un po\' di più su come ti senti?';
  }
}
```

In `lib/app/providers.dart` aggiungi import e provider (senza toccare il resto):
```dart
import '../features/chat/ai_provider.dart';
```
```dart
final aiProviderProvider = Provider<AIProvider>((ref) => EchoAIProvider());
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/ai_provider_test.dart && flutter analyze
```
Expected: PASS (3 test), analyze pulito.
```bash
git add lib/features/chat/ai_provider.dart lib/app/providers.dart test/features/chat/ai_provider_test.dart
git commit -m "feat: AIProvider (interfaccia + EchoAIProvider) + system prompt CBT"
```

---

### Task 4: ChatPage (gating dal guardrail) + integrazione AppShell

**Files:**
- Create: `lib/features/chat/chat_page.dart`
- Modify: `lib/features/shell/app_shell.dart` (tab Chat → `ChatPage`)
- Test: `test/features/chat/chat_page_test.dart`
- Test (eventuale ripple): `test/features/shell/app_shell_test.dart`

**Interfaces:**
- Consumes: `isCrisisText` (Task 1), `EmergencySupport` (Task 2), `aiProviderProvider` + `ChatTurn`/`ChatRole` (Task 3).
- Produces:
  - `class ChatPage extends ConsumerStatefulWidget` — lista messaggi in memoria; campo input + invio. All'invio: se `isCrisisText(testo)` → aggiunge un turno di sistema e mostra `EmergencySupport`, **senza** chiamare l'AI; altrimenti aggiunge il turno utente, chiama `aiProviderProvider.reply(...)`, aggiunge la risposta di Eliza.
- Modifica `AppShell`: il body del tab 1 (Chat) è `const ChatPage()` invece del placeholder.

- [ ] **Step 1: Scrivi il test (fallisce)**

`test/features/chat/chat_page_test.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/features/chat/ai_provider.dart';
import 'package:open_well_being/features/chat/chat_page.dart';

class _RecordingProvider implements AIProvider {
  int calls = 0;
  @override
  Future<String> reply(String userMessage, List<ChatTurn> history) async {
    calls++;
    return 'risposta-di-livie';
  }
}

void main() {
  Widget harness(_RecordingProvider p) => ProviderScope(
        overrides: [aiProviderProvider.overrideWithValue(p)],
        child: const MaterialApp(home: Scaffold(body: ChatPage())),
      );

  testWidgets('messaggio normale: chiama l\'AI e mostra la risposta', (tester) async {
    final p = _RecordingProvider();
    await tester.pumpWidget(harness(p));
    await tester.enterText(find.byType(TextField), 'mi sento ansioso');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    expect(p.calls, 1);
    expect(find.text('risposta-di-livie'), findsOneWidget);
  });

  testWidgets('messaggio di crisi: NON chiama l\'AI e mostra emergenza', (tester) async {
    final p = _RecordingProvider();
    await tester.pumpWidget(harness(p));
    await tester.enterText(find.byType(TextField), 'voglio morire');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    expect(p.calls, 0);
    expect(find.textContaining('servizio di emergenza'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/chat_page_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/chat/chat_page.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import 'ai_provider.dart';
import 'crisis_detector.dart';
import 'emergency.dart';

class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final TextEditingController _input = TextEditingController();
  final List<ChatTurn> _turns = [];
  bool _crisis = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();

    // GUARDRAIL: prima di tutto.
    if (isCrisisText(text)) {
      setState(() {
        _turns.add(const ChatTurn(ChatRole.system,
            'Sembra che tu stia attraversando un momento molto difficile.'));
        _crisis = true;
      });
      return; // NON chiamare l'AI.
    }

    setState(() => _turns.add(ChatTurn(ChatRole.user, text)));
    final reply = await ref.read(aiProviderProvider).reply(text, List.of(_turns));
    if (!mounted) return;
    setState(() => _turns.add(ChatTurn(ChatRole.livie, reply)));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (final t in _turns)
                Align(
                  alignment: t.role == ChatRole.user
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(t.text),
                    ),
                  ),
                ),
              if (_crisis) ...[
                const SizedBox(height: 8),
                const EmergencySupport(),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  decoration: const InputDecoration(
                    hintText: 'Scrivi a Eliza…',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              IconButton(icon: const Icon(Icons.send), onPressed: _send),
            ],
          ),
        ),
      ],
    );
  }
}
```

In `lib/features/shell/app_shell.dart`: importa `../chat/chat_page.dart` e nel body usa `ChatPage` per il tab 1. Estendi la logica del body (attualmente `_index == 0 ? HomePage(...) : PlaceholderPage(...)`):
```dart
      body: switch (_index) {
        0 => HomePage(onTalkToEliza: () => setState(() => _index = 1)),
        1 => const ChatPage(),
        _ => PlaceholderPage(_labels[_index]),
      },
```

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`, tutti verdi; analyze pulito. Se un test della shell che renderizza il tab Chat ora fallisce, aggiorna SOLO l'asserzione del body interessata (il tab Chat ora mostra `ChatPage`, non "Contenuto: Chat"), senza cambiare i requisiti di navigazione.

- [ ] **Step 5: Commit**

```bash
git add lib/features/chat/chat_page.dart lib/features/shell/app_shell.dart test/features/chat/chat_page_test.dart test/features/shell
git commit -m "feat: ChatPage con guardrail anti-crisi + integrazione AppShell"
```

---

## Verifica finale del piano

- [ ] `export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo EXIT=$?` → `EXIT=0`, tutti verdi.
- [ ] `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura spec:** ✅ guardrail anti-crisi PRIMA del provider (Task 1+4), risorse di emergenza + disclaimer (Task 2+4), AIProvider dietro interfaccia con echo (Task 3), chat UI gated + integrazione (Task 4). **Deferito/documentato:** inferenza Gemma reale (dietro `AIProvider`); persistenza della chat (in memoria per ora); tap-to-call reale (`onCall` iniettabile, `url_launcher` al wiring); localizzazione lessico/numeri; **revisione clinica del lessico e verifica dei numeri (obbligatoria prima del rilascio)**.

**Scan placeholder:** ✅ nessun TBD; codice/comandi reali; note sul ripple shell e sull'allineamento testo-disclaimer esplicite.

**Coerenza tipi:** ✅ `isCrisisText`, `EmergencySupport`/`onCall`, `AIProvider.reply`/`ChatTurn`/`ChatRole`, `aiProviderProvider`, `ChatPage` coerenti tra definizione e uso.
