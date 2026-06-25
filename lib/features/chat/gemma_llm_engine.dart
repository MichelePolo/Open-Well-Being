import 'package:flutter_gemma/flutter_gemma.dart';

import 'ai_provider.dart';
import 'llm_engine.dart';

/// Implementazione reale di [LlmEngine] basata su `flutter_gemma` (LiteRT-LM).
///
/// DEVICE-ONLY: richiede arm64, modello `.litertlm` (Gemma 4 E2B, ~2,6 GB)
/// scaricato da HuggingFace al primo avvio; il system prompt è iniettato
/// NATIVAMENTE (`createChat(systemInstruction:)`), non anteposto al messaggio.
/// Non viene esercitata dai test headless (il default resta
/// [UnavailableLlmEngine]); l'override avviene in `main.dart`.
class GemmaLlmEngine implements LlmEngine {
  GemmaLlmEngine({
    this.modelUrl =
        'https://huggingface.co/litert-community/gemma-4-E2B-it-litert-lm/resolve/main/gemma-4-E2B-it.litertlm',
    this.modelFilename = 'gemma-4-E2B-it.litertlm',
    this.maxTokens = 2049,
  });

  /// URL del file `.litertlm` (Gemma 4 E2B) su HuggingFace. La variante mobile
  /// generica (non `_intel_*`/`-web`) è quella per Android arm64.
  final String modelUrl;

  /// Nome file locale, usato per verificare se il modello è già installato.
  final String modelFilename;

  /// Finestra di contesto (KV-cache): system prompt + tutti i turni + risposta.
  /// Minimo richiesto 1024; alzato a 2049 per tenere conversazioni più lunghe
  /// (~doppia memoria di dialogo) a costo di più RAM/latenza. Oltre la finestra,
  /// flutter_gemma scarta i turni più vecchi (finestra scorrevole).
  final int maxTokens;

  LlmModelStatus _status = LlmModelStatus.absent;
  InferenceModel? _model;

  /// Sessione di chat PERSISTENTE della conversazione corrente. Per i modelli
  /// `.litertlm` su Android il template e la memoria dei turni sono gestiti dal
  /// motore nativo: va riusata la stessa sessione, inviando solo il messaggio
  /// nuovo a ogni turno. Ricrearla a ogni messaggio (come prima) perdeva il
  /// contesto → risposte ripetitive/scollegate.
  InferenceChat? _chat;

  @override
  LlmModelStatus get status => _status;

  /// Installa il modello impostandolo come ATTIVO. `install()` è idempotente:
  /// se il file è già su disco salta il download e aggiorna solo l'attivo —
  /// risolve un "active model" stale (es. un vecchio `.task` rimasto da build
  /// precedenti, che con il solo engine LiteRT-LM darebbe
  /// "No inference engine can handle this model").
  Future<void> _install({void Function(double)? onProgress}) {
    // IMPORTANTE: `installModel` NON deduce il formato dall'URL — senza fileType
    // userebbe il default ModelFileType.task, registrando il nostro `.litertlm`
    // come `.task` (→ "No inference engine can handle this model"). Va esplicitato.
    var builder = FlutterGemma.installModel(
      modelType: ModelType.gemmaIt,
      fileType: ModelFileType.litertlm,
    ).fromNetwork(modelUrl);
    if (onProgress != null) {
      builder = builder.withProgress((p) => onProgress(p / 100.0));
    }
    return builder.install();
  }

  /// Disinstalla ogni modello diverso da quello attivo (es. il vecchio Gemma 3
  /// 1B dopo l'upgrade, o un `.task` rimasto da build precedenti). Necessario
  /// perché `flutter_gemma` ripristina l'"active model" persistito al riavvio:
  /// finché il vecchio file esiste può tornare attivo e — con il solo engine
  /// LiteRT-LM — far fallire l'inferenza ("No inference engine can handle this
  /// model"). Libera anche lo spazio del modello precedente. Best-effort.
  Future<void> _purgeStaleModels() async {
    try {
      for (final id in await FlutterGemma.listInstalledModels()) {
        if (id != modelFilename) {
          await FlutterGemma.uninstallModel(id);
        }
      }
    } catch (_) {
      // best-effort: se fallisce, il fallback è il _install() just-in-time.
    }
  }

  /// All'avvio: se il modello è già su disco, rimuove i modelli stale e forza il
  /// modello corrente come attivo (niente ri-download), poi segna ready.
  Future<void> refreshStatus() async {
    try {
      if (await FlutterGemma.isModelInstalled(modelFilename)) {
        await _purgeStaleModels();
        await _install(); // idempotente: nessun download, imposta l'attivo
        _status = LlmModelStatus.ready;
      }
    } catch (_) {
      // stato invariato: il controller resterà su 'absent'.
    }
  }

  @override
  Future<void> downloadModel({void Function(double progress)? onProgress}) async {
    _status = LlmModelStatus.downloading;
    try {
      await _purgeStaleModels();
      // Sempre install(): se già presente salta il download ma imposta l'attivo.
      await _install(onProgress: onProgress);
      onProgress?.call(1.0);
      _status = LlmModelStatus.ready;
    } catch (_) {
      _status = LlmModelStatus.error;
      rethrow;
    }
  }

  Future<InferenceModel> _activeModel() async {
    if (_model != null) return _model!;
    // Forza il modello corrente come attivo SUBITO prima di leggerlo: nessun
    // intervallo in cui la rehydration di flutter_gemma rimetta attivo uno stale.
    await _install();
    return _model = await FlutterGemma.getActiveModel(maxTokens: maxTokens);
  }

  @override
  Future<String> generate({
    required String system,
    required List<ChatTurn> history,
    required String message,
  }) async {
    final model = await _activeModel();
    // SESSIONE PERSISTENTE: una conversazione = una chat nativa che mantiene il
    // contesto (turni utente E risposte del modello). `history` vuota = nuova
    // conversazione → nuova sessione con il system prompt corrente. Altrimenti
    // si riusa la sessione e si invia SOLO il messaggio nuovo: il motore nativo
    // (.litertlm) ha già i turni precedenti nella sua KV-cache.
    if (history.isEmpty || _chat == null) {
      final chat = await model.createChat(systemInstruction: system);
      // Fallback: se ricreiamo a metà conversazione (sessione persa), ripopola
      // il contesto dalla history redatta, escludendo i turni di sistema (UI).
      for (final turn in history) {
        if (turn.role == ChatRole.system) continue;
        await chat.addQueryChunk(
          Message.text(text: turn.text, isUser: turn.role == ChatRole.user),
        );
      }
      _chat = chat;
    }
    final chat = _chat!;
    await chat.addQueryChunk(Message.text(text: message, isUser: true));
    final response = await chat.generateChatResponse();
    return switch (response) {
      TextResponse(:final token) => token,
      ThinkingResponse(:final content) => content,
      _ => '', // FunctionCall non previsto in chat CBT → guardAiOutput darà il ripiego
    };
  }
}
