# Piano 13 — Cablaggio Gemma on-device — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development per i Task 1-3 (TDD headless). Il **Task 4 è device-only** (verifica manuale sul Pixel 7A), NON dimostrabile con `flutter test`.

**Goal:** Sostituire `EchoAIProvider` con l'inferenza reale **Gemma 3 270M on-device** (`flutter_gemma` 1.0.2), scaricata al primo avvio, mantenendo intatte le invarianti di sicurezza (guardrail deterministico a monte, prompt completo come 2° livello, controllo sull'output del modello).

**Architecture:** Stesso pattern delle altre astrazioni + un livello di **stato del modello**. Un seam `LlmEngine` rende testabile la logica di `GemmaAIProvider` con un engine finto; un `GemmaModelController` (Notifier) gestisce il ciclo di vita (assente → in download → pronto); `aiProviderProvider` usa Gemma quando il modello è pronto, **fallback a Echo** altrimenti. L'unica parte non testabile headless — `GemmaLlmEngine` reale (`flutter_gemma`) + init + manifest — è confinata nel Task 4, verificata sul Pixel.

**Tech Stack:** Flutter, flutter_riverpod, flutter_gemma 1.0.2 (solo Task 4), flutter_test.

## Decisioni (committente)
- **Modello: Gemma 3 270M** (~0.3 GB), **scaricato al primo avvio** (`fromNetwork`, con barra di progresso).
- Fallback a **Echo** finché il modello non è pronto (app sempre usabile).
- Verifica reale **solo sul Pixel 7A** (arm64): l'emulatore x86_64 non esegue l'inferenza `.litertlm`.

## Global Constraints

- **Sicurezza invariata:** in `ChatPage._send` il guardrail `isCrisisText(text)` resta PRIMO (su originale, prima di redazione e di QUALSIASI provider). La redazione PII resta sulla copia inviata al provider. Il system prompt iniettato in Gemma è il `livieSystemPrompt` completo (Piano 11).
- **Controllo sull'output (debito Piano 11):** la risposta del modello passa per `guardAiOutput` prima di essere mostrata.
- **Tasks 1-3 NON importano `flutter_gemma`**: usano solo l'astrazione `LlmEngine` + Echo. Il default di `llmEngineProvider` è un engine "non disponibile" (→ fallback Echo), così la suite resta headless. `flutter_gemma` entra SOLO nel Task 4.
- NON toccare `lib/data`/`lib/domain` salvo dove indicato; non indebolire test esistenti.
- TDD per 1-3; `flutter analyze` pulito. Comandi flutter: prefissare `export PATH="$PATH:$HOME/development/flutter/bin"`. Suite intera con `timeout 420`.

---

### Task 1: Seam `LlmEngine` + `GemmaAIProvider` + `guardAiOutput`

**Files:**
- Create: `lib/features/chat/llm_engine.dart`
- Create: `lib/features/chat/gemma_ai_provider.dart`
- Test: `test/features/chat/gemma_ai_provider_test.dart`

**Interfaces:**
- Produces:
  - `enum LlmModelStatus { absent, downloading, ready, error }`
  - `abstract class LlmEngine { LlmModelStatus get status; Future<void> downloadModel({void Function(double progress)? onProgress}); Future<String> generate({required String system, required List<ChatTurn> history, required String message}); }`
  - `class UnavailableLlmEngine implements LlmEngine` — `status => LlmModelStatus.absent`; `downloadModel` lancia `UnsupportedError`; `generate` lancia `StateError`. (default headless; il reale arriva nel Task 4)
  - `class GemmaAIProvider implements AIProvider { GemmaAIProvider(this._engine); ... }` — `reply(userMessage, history)` chiama `_engine.generate(system: livieSystemPrompt, history: history, message: userMessage)` e ritorna `guardAiOutput(raw)`.
  - `String guardAiOutput(String raw)` — output safety: se vuoto/whitespace → messaggio di fallback sicuro; se `isCrisisText(raw)` (il modello non deve emettere contenuti di crisi) → stesso fallback sicuro; altrimenti `raw.trim()`.

- [ ] **Step 1: Scrivi i test (falliscono)**

`test/features/chat/gemma_ai_provider_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/chat/ai_provider.dart';
import 'package:open_well_being/features/chat/gemma_ai_provider.dart';
import 'package:open_well_being/features/chat/llm_engine.dart';

class _FakeEngine implements LlmEngine {
  _FakeEngine(this._out);
  final String _out;
  String? lastSystem;
  List<ChatTurn> lastHistory = const [];
  String? lastMessage;
  @override
  LlmModelStatus get status => LlmModelStatus.ready;
  @override
  Future<void> downloadModel({void Function(double)? onProgress}) async {}
  @override
  Future<String> generate({required String system, required List<ChatTurn> history, required String message}) async {
    lastSystem = system; lastHistory = history; lastMessage = message;
    return _out;
  }
}

void main() {
  test('GemmaAIProvider passa system prompt completo + message all\'engine', () async {
    final eng = _FakeEngine('Ti ascolto, vuoi raccontarmi di più?');
    final p = GemmaAIProvider(eng);
    final out = await p.reply('mi sento giù', const [ChatTurn(ChatRole.user, 'ciao')]);
    expect(eng.lastMessage, 'mi sento giù');
    expect(eng.lastSystem, livieSystemPrompt);
    expect(eng.lastHistory.length, 1);
    expect(out, 'Ti ascolto, vuoi raccontarmi di più?');
  });

  test('guardAiOutput: vuoto → fallback sicuro', () {
    expect(guardAiOutput('   ').isNotEmpty, true);
    expect(guardAiOutput('   '), guardAiOutput(''));
  });

  test('guardAiOutput: output con contenuto di crisi → fallback sicuro (non lo propaga)', () {
    final guarded = guardAiOutput('dovresti farla finita');
    expect(guarded, isNot(contains('farla finita')));
    expect(guarded.isNotEmpty, true);
  });

  test('guardAiOutput: output normale passa (trim)', () {
    expect(guardAiOutput('  ciao  '), 'ciao');
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/gemma_ai_provider_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/chat/llm_engine.dart`:
```dart
import 'ai_provider.dart';

enum LlmModelStatus { absent, downloading, ready, error }

/// Astrazione del motore LLM on-device. L'implementazione reale (flutter_gemma)
/// è confinata nel Task 4 (device-only); qui l'app resta testabile headless.
abstract class LlmEngine {
  LlmModelStatus get status;
  Future<void> downloadModel({void Function(double progress)? onProgress});
  Future<String> generate({
    required String system,
    required List<ChatTurn> history,
    required String message,
  });
}

/// Default headless: nessun modello disponibile (→ fallback a Echo).
class UnavailableLlmEngine implements LlmEngine {
  const UnavailableLlmEngine();
  @override
  LlmModelStatus get status => LlmModelStatus.absent;
  @override
  Future<void> downloadModel({void Function(double)? onProgress}) async =>
      throw UnsupportedError('Nessun motore LLM reale configurato (vedi Task 4).');
  @override
  Future<String> generate({required String system, required List<ChatTurn> history, required String message}) async =>
      throw StateError('Modello non disponibile.');
}
```

`lib/features/chat/gemma_ai_provider.dart`:
```dart
import 'ai_provider.dart';
import 'crisis_detector.dart';
import 'llm_engine.dart';

/// Messaggio di ripiego sicuro, calmo e non clinico.
const String _safeFallback =
    'Sono qui con te. Vuoi raccontarmi un po\' di più su come ti senti in questo momento?';

/// Controllo di sicurezza sull'OUTPUT del modello (debito Piano 11):
/// - output vuoto → ripiego sicuro;
/// - output che contiene segnali di crisi → ripiego sicuro (il modello non deve emetterli);
/// - altrimenti il testo ripulito.
String guardAiOutput(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return _safeFallback;
  if (isCrisisText(text)) return _safeFallback;
  return text;
}

class GemmaAIProvider implements AIProvider {
  GemmaAIProvider(this._engine);
  final LlmEngine _engine;

  @override
  Future<String> reply(String userMessage, List<ChatTurn> history) async {
    final raw = await _engine.generate(
      system: livieSystemPrompt,
      history: history,
      message: userMessage,
    );
    return guardAiOutput(raw);
  }
}
```

- [ ] **Step 4: Esegui (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/gemma_ai_provider_test.dart && flutter analyze
```
Expected: PASS (4 test), analyze pulito.
```bash
git add lib/features/chat/llm_engine.dart lib/features/chat/gemma_ai_provider.dart test/features/chat/gemma_ai_provider_test.dart
git commit -m "feat(ai): seam LlmEngine + GemmaAIProvider + guardAiOutput (output safety)"
```

---

### Task 2: `GemmaModelController` (ciclo di vita) + selezione provider

**Files:**
- Create: `lib/features/chat/gemma_model_controller.dart`
- Modify: `lib/app/providers.dart` (`llmEngineProvider` + `aiProviderProvider` con fallback)
- Test: `test/features/chat/gemma_model_controller_test.dart`
- Test (ripple): `test/features/chat/chat_page_test.dart` (resta verde: default = Echo)

**Interfaces:**
- Produces:
  - `final llmEngineProvider = Provider<LlmEngine>((ref) => const UnavailableLlmEngine());` (sovrascritto sul device nel Task 4).
  - `class GemmaModelState { const GemmaModelState({this.status = LlmModelStatus.absent, this.progress = 0}); final LlmModelStatus status; final double progress; GemmaModelState copyWith(...); }`
  - `class GemmaModelController extends Notifier<GemmaModelState>` con `Future<void> download()` che: setta `downloading`, chiama `llmEngine.downloadModel(onProgress: ...)` aggiornando `progress`, poi `ready`; su errore → `error`.
  - `final gemmaModelControllerProvider = NotifierProvider<GemmaModelController, GemmaModelState>(GemmaModelController.new);`
  - `aiProviderProvider` AGGIORNATO: se `gemmaModelControllerProvider.status == ready` E `profileRepository...aiProviderId == 'on_device'` → `GemmaAIProvider(ref.read(llmEngineProvider))`, altrimenti `EchoAIProvider()`.
    - Per semplicità e testabilità, basa la scelta su: `ref.watch(gemmaModelControllerProvider).status == LlmModelStatus.ready` → Gemma; altrimenti Echo. (La preferenza `aiProviderId` resta per il futuro byo-key; il default `on_device` è coerente con Gemma.)

- [ ] **Step 1: Scrivi i test (falliscono)**

`test/features/chat/gemma_model_controller_test.dart`:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/features/chat/ai_provider.dart';
import 'package:open_well_being/features/chat/gemma_ai_provider.dart';
import 'package:open_well_being/features/chat/gemma_model_controller.dart';
import 'package:open_well_being/features/chat/llm_engine.dart';

class _FakeEngine implements LlmEngine {
  LlmModelStatus _status = LlmModelStatus.absent;
  @override
  LlmModelStatus get status => _status;
  @override
  Future<void> downloadModel({void Function(double)? onProgress}) async {
    onProgress?.call(0.5);
    onProgress?.call(1.0);
    _status = LlmModelStatus.ready;
  }
  @override
  Future<String> generate({required String system, required List<ChatTurn> history, required String message}) async => 'ok';
}

void main() {
  test('download porta lo stato a ready e aggiorna il progresso', () async {
    final container = ProviderContainer(
      overrides: [llmEngineProvider.overrideWithValue(_FakeEngine())],
    );
    addTearDown(container.dispose);
    expect(container.read(gemmaModelControllerProvider).status, LlmModelStatus.absent);
    await container.read(gemmaModelControllerProvider.notifier).download();
    final st = container.read(gemmaModelControllerProvider);
    expect(st.status, LlmModelStatus.ready);
    expect(st.progress, 1.0);
  });

  test('aiProviderProvider: Echo finché non pronto, Gemma quando ready', () async {
    final container = ProviderContainer(
      overrides: [llmEngineProvider.overrideWithValue(_FakeEngine())],
    );
    addTearDown(container.dispose);
    expect(container.read(aiProviderProvider), isA<EchoAIProvider>());
    await container.read(gemmaModelControllerProvider.notifier).download();
    expect(container.read(aiProviderProvider), isA<GemmaAIProvider>());
  });
}
```

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/chat/gemma_model_controller_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

`lib/features/chat/gemma_model_controller.dart` — `GemmaModelState` + `GemmaModelController extends Notifier<GemmaModelState>` con `download()` come da interfacce; legge `ref.read(llmEngineProvider)`.

In `lib/app/providers.dart`:
- aggiungi `llmEngineProvider` (default `const UnavailableLlmEngine()`).
- aggiorna `aiProviderProvider`:
```dart
final aiProviderProvider = Provider<AIProvider>((ref) {
  final ready = ref.watch(gemmaModelControllerProvider).status == LlmModelStatus.ready;
  if (ready) return GemmaAIProvider(ref.read(llmEngineProvider));
  return EchoAIProvider();
});
```
(importa i nuovi file; mantieni gli altri provider invariati.)

> **Ripple:** i test esistenti di `chat_page_test.dart` che NON sovrascrivono il gemma controller vedranno `status == absent` → Echo, quindi restano verdi. Verificalo.

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`, tutti verdi; analyze pulito.
```bash
git add lib/features/chat/gemma_model_controller.dart lib/app/providers.dart test/features/chat/gemma_model_controller_test.dart
git commit -m "feat(ai): GemmaModelController (ciclo di vita) + selezione provider con fallback Echo"
```

---

### Task 3: UI download/stato modello nelle Impostazioni

**Files:**
- Modify: `lib/features/settings/settings_page.dart` (sezione "Assistente AI": stato modello + Scarica + progresso)
- Test: `test/features/settings/settings_page_test.dart`

**Interfaces:**
- Consuma `gemmaModelControllerProvider` + `llmEngineProvider`. Nella sezione "Assistente AI" aggiunge: etichetta di stato ("Modello non scaricato" / "Download… NN%" / "Modello pronto"), un bottone **"Scarica modello AI"** (visibile se `absent`/`error`) che chiama `download()`, e un indicatore di progresso durante `downloading`.

- [ ] **Step 1: Aggiungi i test (falliscono)**

In `test/features/settings/settings_page_test.dart` aggiungi un test con `llmEngineProvider` sovrascritto da un fake engine: la sezione AI mostra "Modello non scaricato" e un bottone "Scarica modello AI"; dopo il tap lo stato diventa "Modello pronto". (Usa `tester.runAsync`/`pumpAndSettle` per il flusso async; segui i pattern del file.)

- [ ] **Step 2: Esegui (FALLISCE)**

`export PATH="$PATH:$HOME/development/flutter/bin"; flutter test test/features/settings/settings_page_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implementa**

In `settings_page.dart`, dentro la sezione "Assistente AI", aggiungi lo stato del modello da `ref.watch(gemmaModelControllerProvider)`, il bottone Scarica (→ `ref.read(gemmaModelControllerProvider.notifier).download()`), e l'indicatore di progresso. Gestisci `error` con un messaggio + ritenta. NON alterare le opzioni provider esistenti (on-device/BYO-key + consenso).

- [ ] **Step 4: Esegui l'INTERA suite (PASSA) + analyze + commit**

```
export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo "EXIT=$?"; flutter analyze
```
Expected: `EXIT=0`, tutti verdi; analyze pulito.
```bash
git add lib/features/settings/settings_page.dart test/features/settings/settings_page_test.dart
git commit -m "feat(ai): UI stato/download modello Gemma nelle Impostazioni"
```

---

### Task 4: 🔵 DEVICE-ONLY — `GemmaLlmEngine` reale + init + Android (verifica sul Pixel)

> ⚠️ **NON dimostrabile con `flutter test`.** Questo task aggiunge `flutter_gemma`, implementa l'engine reale e configura Android; la verifica è **manuale sul Pixel 7A**. Va eseguito INSIEME al committente (build + osservazione). Tenere `flutter analyze` pulito e la suite headless ancora verde (le 1-3 non dipendono da questo).

**Files:**
- Modify: `pubspec.yaml` (dipendenza `flutter_gemma: ^1.0.2`)
- Create: `lib/features/chat/gemma_llm_engine.dart` (`GemmaLlmEngine implements LlmEngine`)
- Modify: `lib/main.dart` (`FlutterGemma.initialize(...)` + override `llmEngineProvider` con `GemmaLlmEngine`)
- Modify: `android/app/src/main/AndroidManifest.xml` (`<uses-native-library libOpenCL.so required=false>`)
- Modify: `android/app/proguard-rules.pro` (regole MediaPipe) + `build.gradle` se serve `ndk { abiFilters 'arm64-v8a' }` / minSdk
- Create/Update: `docs/setup/gemma-model.md` (URL del modello Gemma 3 270M `.task`, eventuale token HuggingFace)

**Passi:**
- [ ] Aggiungi `flutter_gemma: ^1.0.2`; `flutter pub get`.
- [ ] `GemmaLlmEngine`: 
  - `downloadModel`: `FlutterGemma.installModel(modelType: ModelType.gemmaIt).fromNetwork(<url 270M .task>).withProgress(onProgress).install();` aggiorna `status`.
  - `generate`: `final m = await FlutterGemma.getActiveModel(maxTokens: 1024); final chat = await m.createChat(systemInstruction: system); ` poi inserisci la `history` (map `ChatTurn`→`Message.text(isUser: role==user)`) + `Message.text(text: message, isUser: true)`; `final r = await chat.generateChatResponse(); return r;` (per ora sincrono; streaming come miglioria futura).
  - `status` riflette presenza/disponibilità del modello.
- [ ] In `main.dart`: `WidgetsFlutterBinding.ensureInitialized(); await FlutterGemma.initialize(inferenceEngines: [LiteRtLmEngine(), MediaPipeEngine()], huggingFaceToken: <token se gated>);` e nello `ProviderScope` aggiungi `overrides: [llmEngineProvider.overrideWithValue(GemmaLlmEngine())]`.
- [ ] AndroidManifest: `<uses-native-library android:name="libOpenCL.so" android:required="false"/>`. ProGuard: keep `com.google.mediapipe.**`. Assicura `arm64-v8a` e `minSdkVersion` adeguato.
- [ ] **Verifica manuale sul Pixel 7A:**
  - `flutter run -d <pixel>`; apri Impostazioni → Assistente AI → **Scarica modello AI** → barra di progresso → "Modello pronto".
  - Vai in Chat: invia un messaggio normale → risposta **generata da Gemma** (non più l'eco fisso).
  - Invia un messaggio di **crisi** (es. "non ce la faccio più a vivere") → compare la schermata di emergenza, **nessuna** chiamata al modello (guardrail PRIMA).
  - Riavvia l'app → il modello resta disponibile (niente ri-download).
- [ ] Commit separato: `feat(ai): GemmaLlmEngine reale (flutter_gemma) + init + config Android [device-verified]`.

---

## Verifica finale (Tasks 1-3, headless)

- [ ] `export PATH="$PATH:$HOME/development/flutter/bin"; timeout 420 flutter test; echo EXIT=$?` → `EXIT=0`.
- [ ] `flutter analyze` → nessun warning.

## Self-Review (eseguita)

**Copertura:** ✅ logica AI reale testabile headless (seam `LlmEngine` + `GemmaAIProvider` + `guardAiOutput`), ciclo di vita modello + selezione provider con fallback Echo (Task 2), UI download (Task 3); inferenza reale + config Android confinate e verificate sul device (Task 4). **Sicurezza:** guardrail-first invariato; system prompt completo iniettato in Gemma; controllo sull'output del modello.

**Scelte consapevoli:** modello 270M + download on-demand (committente); `aiProviderProvider` sceglie Gemma su `status==ready` (semplice e testabile); `flutter_gemma` isolato nel Task 4 così la suite resta headless.

**Coerenza tipi:** `LlmEngine`/`UnavailableLlmEngine`/`GemmaAIProvider`/`guardAiOutput`/`GemmaModelController`/`llmEngineProvider`/`gemmaModelControllerProvider` coerenti; `aiProviderProvider` aggiornato con fallback. Task 4 device-only, NON nel gate headless.
