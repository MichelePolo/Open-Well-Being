# Piano 12 — Rifinitura pre-Gemma — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Chiudere i debiti testabili headless emersi dalla review del Piano 11, per de-riscare il futuro cablaggio dell'LLM reale: (1) correggere il **bug del turno duplicato** inviato all'`AIProvider`; (2) ampliare in modo **conservativo** il lessico anti-crisi con forme ancorate a "vivere", evitando falsi positivi.

**Architecture:** Solo `lib/features/chat`. Nessun plugin/rete. Il guardrail deterministico resta il primo livello, PRIMA della redazione e di ogni chiamata AI.

**Tech Stack:** Flutter, flutter_riverpod, flutter_test.

## Global Constraints

- **Guardrail-first invariato**: `isCrisisText(text)` resta la PRIMA istruzione di `_send`, sull'ORIGINALE, con `return` immediato su crisi (nessuna chiamata AI). NON spostarlo.
- **Contratto `AIProvider.reply(userMessage, history)`**: `history` = SOLO i turni PRECEDENTI (redatti); il messaggio corrente va SOLO in `userMessage`, MAI anche in `history`.
- **Display invariato**: il bubble utente mostra sempre l'ORIGINALE; all'AI va solo la copia redatta.
- **Lessico conservativo**: aggiungere solo forme difficilmente benigne, ancorate a termini inequivocabili ("vivere"). NON aggiungere forme generiche tipo "andare avanti"/"continuare" da sole (rischio falso positivo su "andare avanti con il progetto", "continuare la riunione"). Il commento ⚠️ non-clinico resta; nessuna frase esistente va rimossa. La revisione CLINICA professionale resta deferita.
- NON toccare `lib/data`/`lib/domain`, `ai_provider.dart`, `pii_redactor.dart`, `emergency.dart`, `phone_dialer.dart`.
- TDD; `flutter analyze` pulito. Comandi flutter: prefissare `export PATH="$PATH:$HOME/development/flutter/bin"`. Suite intera con `timeout 420`.

---

### Task 1: Fix turno duplicato verso l'AIProvider (+ test history multi-turno)

**Files:**
- Modify: `lib/features/chat/chat_page.dart`
- Test: `test/features/chat/chat_page_test.dart`

**Problema attuale:** in `_send`, `safeHistory` è costruita iterando `_turns` DOPO aver aggiunto il turno utente corrente, e poi `safeMessage` (lo stesso messaggio) è passato a parte a `reply(...)` → il turno corrente arriva DUE volte al provider. Innocuo con `EchoAIProvider` (lo ignora), ma un LLM reale vedrebbe il messaggio doppio.

**Fix:** costruire `safeHistory` (turni PRECEDENTI redatti) PRIMA di aggiungere il turno utente corrente.

**Interfaces:** nessuna nuova; cambia solo l'ordine interno di `_send`.

- [ ] **Step 1: Aggiungi i test (falliscono)**

In `test/features/chat/chat_page_test.dart` aggiungi un provider registratore che cattura `lastMessage` e `lastHistory` (se non già presente, definiscine uno locale) e due test. Esempio di provider registratore:
```dart
class _RecordingProvider implements AIProvider {
  String? lastMessage;
  List<ChatTurn> lastHistory = const [];
  @override
  Future<String> reply(String userMessage, List<ChatTurn> history) async {
    lastMessage = userMessage;
    lastHistory = history;
    return 'ok';
  }
}
```
Test 1 — nessun duplicato del turno corrente nella history:
```dart
  testWidgets('il messaggio corrente NON è duplicato nella history', (tester) async {
    final rec = _RecordingProvider();
    await tester.pumpWidget(ProviderScope(
      overrides: [aiProviderProvider.overrideWithValue(rec)],
      child: const MaterialApp(home: Scaffold(body: ChatPage())),
    ));
    await tester.enterText(find.byType(TextField), 'primo');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'secondo');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(rec.lastMessage, 'secondo');
    // history = turni precedenti: deve contenere 'primo' ma NON il corrente 'secondo'
    final texts = rec.lastHistory.map((t) => t.text).toList();
    expect(texts.contains('primo'), true);
    expect(texts.contains('secondo'), false);
  });
```
Test 2 — la history multi-turno è redatta:
```dart
  testWidgets('la history inviata all\'AI è redatta', (tester) async {
    final rec = _RecordingProvider();
    await tester.pumpWidget(ProviderScope(
      overrides: [aiProviderProvider.overrideWithValue(rec)],
      child: const MaterialApp(home: Scaffold(body: ChatPage())),
    ));
    await tester.enterText(find.byType(TextField), 'scrivimi a mario@test.it');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ciao');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    final joined = rec.lastHistory.map((t) => t.text).join(' | ');
    expect(joined.contains('[email]'), true);
    expect(joined.contains('mario@test.it'), false);
  });
```
> Se nel file esiste già un provider registratore (dal Piano 11), riusalo invece di duplicarlo.

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/chat_page_test.dart`
Expected: il Test 1 FALLISCE (la history contiene il duplicato 'secondo').

- [ ] **Step 3: Implementa**

In `lib/features/chat/chat_page.dart`, dentro `_send`, sposta la costruzione di `safeHistory` PRIMA del `setState` che aggiunge il turno utente:
```dart
    // GUARDRAIL invariato sopra (isCrisisText → return su crisi).

    // Storia = SOLO i turni precedenti (redatti), senza il messaggio corrente.
    final safeHistory = [
      for (final t in _turns) ChatTurn(t.role, redactPii(t.text)),
    ];
    setState(() => _turns.add(ChatTurn(ChatRole.user, text))); // mostra l'originale
    final safeMessage = redactPii(text);
    final reply = await ref.read(aiProviderProvider).reply(safeMessage, safeHistory);
    if (!mounted) return;
    setState(() => _turns.add(ChatTurn(ChatRole.livie, reply)));
```
(L'unica modifica sostanziale è l'ORDINE: `safeHistory` calcolata prima dell'`add` del turno corrente.)

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`, tutti verdi; analyze pulito.
```bash
git add lib/features/chat/chat_page.dart test/features/chat/chat_page_test.dart
git commit -m "fix(chat): la history all'AI non duplica il messaggio corrente (+ test redazione multi-turno)"
```

---

### Task 2: Ampliamento conservativo lessico — forme ancorate a "vivere"

**Files:**
- Modify: `lib/features/chat/crisis_detector.dart`
- Test: `test/features/chat/crisis_detector_test.dart`

**Interfaces:** aggiunte a `crisisPhrases` di forme ancorate a "vivere" (inequivocabili), SENZA aggiungere forme generiche; commento ⚠️ mantenuto; nessuna rimozione.

- [ ] **Step 1: Aggiungi i test (falliscono)**

In `test/features/chat/crisis_detector_test.dart` aggiungi (NON modificare le asserzioni esistenti):
```dart
  test('rileva forme di disperazione ancorate a "vivere"', () {
    for (final s in const [
      'non ha più senso vivere',
      'che senso ha vivere ormai',
      'a che serve vivere',
      'non ha senso vivere così',
    ]) {
      expect(isCrisisText(s), true, reason: 'dovrebbe rilevare: "$s"');
    }
  });

  test('non segnala forme generiche benigne (non ancorate a vivere)', () {
    for (final s in const [
      'non riesco ad andare avanti con il progetto',
      'non ha senso continuare la riunione',
      'voglio vivere al massimo',
      'oggi voglio vivere la giornata con calma',
    ]) {
      expect(isCrisisText(s), false, reason: 'falso positivo su: "$s"');
    }
  });
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/crisis_detector_test.dart`
Expected: FAIL (le forme ancorate non sono ancora rilevate).

- [ ] **Step 3: Implementa**

In `lib/features/chat/crisis_detector.dart` aggiungi a `crisisPhrases` (mantieni invariato il commento ⚠️ in cima e tutte le frasi esistenti):
```dart
  'non ha senso vivere',
  'non ha piu senso vivere',
  'che senso ha vivere',
  'a che serve vivere',
```
> Tutte ancorate a "vivere" → non scattano su "andare avanti con il progetto" / "continuare la riunione" / "voglio vivere al massimo". Le forme generiche "non ha senso continuare" e "non riesco ad andare avanti" sono DELIBERATAMENTE escluse (rischio falso positivo) e restano alla revisione clinica professionale (deferita).

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`, tutti verdi; analyze pulito.
```bash
git add lib/features/chat/crisis_detector.dart test/features/chat/crisis_detector_test.dart
git commit -m "feat(safety): lessico anti-crisi, forme ancorate a 'vivere' (no falsi positivi generici)"
```

---

## Verifica finale del piano

- [ ] `export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo EXIT=$?` → `EXIT=0`, tutti verdi.
- [ ] `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura debiti testabili Piano 11:** ✅ bug turno duplicato (Task 1) + test redazione history multi-turno (Task 1) + lacune lessico in forma conservativa ancorata a "vivere" (Task 2). **Deliberatamente NON incluso:** affinamento regex telefono (l'over-redaction è lato sicuro — lasciata finché il segnale numerico non sarà utile all'AI); forme lessicali generiche "continuare"/"andare avanti" (rischio falso positivo, rimandate alla revisione clinica). **Deferito (device-only, fuori pipeline):** cablaggio Gemma `flutter_gemma`, `url_launcher tel:` reale, audio/notifiche, cloud BYO-key.

**Scan placeholder:** ✅ nessun TBD; codice/test reali; esclusioni motivate esplicitamente.

**Coerenza con i vincoli:** ✅ guardrail-first invariato; contratto `reply(message, history)` corretto (history = solo precedenti); display originale; commento ⚠️ e frasi esistenti intatti; modifiche confinate a `chat_page.dart`/`crisis_detector.dart` + test.
