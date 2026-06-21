import 'package:flutter_gemma/flutter_gemma.dart';

import 'ai_provider.dart';
import 'llm_engine.dart';

/// Implementazione reale di [LlmEngine] basata su `flutter_gemma` (LiteRT-LM).
///
/// DEVICE-ONLY: richiede arm64, modello `.litertlm` (Gemma 3 1B) scaricato da
/// HuggingFace al primo avvio; il system prompt è iniettato NATIVAMENTE
/// (`createChat(systemInstruction:)`), non anteposto al messaggio. Non viene
/// esercitata dai test headless (il default resta [UnavailableLlmEngine]);
/// l'override avviene in `main.dart`.
class GemmaLlmEngine implements LlmEngine {
  GemmaLlmEngine({
    this.modelUrl =
        'https://huggingface.co/litert-community/Gemma3-1B-IT/resolve/main/Gemma3-1B-IT_multi-prefill-seq_q4_ekv4096.litertlm',
    this.modelFilename = 'Gemma3-1B-IT_multi-prefill-seq_q4_ekv4096.litertlm',
    this.maxTokens = 1024,
  });

  /// URL del file `.litertlm` (Gemma 3 1B) su HuggingFace.
  final String modelUrl;

  /// Nome file locale, usato per verificare se il modello è già installato.
  final String modelFilename;

  /// Finestra di contesto (KV-cache). I modelli richiedono almeno 1024.
  final int maxTokens;

  LlmModelStatus _status = LlmModelStatus.absent;
  InferenceModel? _model;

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

  /// Disinstalla ogni modello diverso dal nostro 1B (es. un vecchio `.task`
  /// rimasto da build precedenti). Necessario perché `flutter_gemma` ripristina
  /// l'"active model" persistito al riavvio: finché il file `.task` esiste può
  /// tornare attivo e — con il solo engine LiteRT-LM — fa fallire l'inferenza
  /// ("No inference engine can handle this model"). Best-effort.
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
  /// 1B come attivo (niente ri-download), poi segna ready.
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
    // Forza il 1B come attivo SUBITO prima di leggerlo: nessun intervallo in cui
    // la rehydration di flutter_gemma possa rimettere attivo un modello stale.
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
    // Chat "stateless": ricostruiamo il contesto a ogni chiamata. Il system
    // prompt di sicurezza è iniettato nativamente; la history (già redatta a
    // monte) viene rigiocata escludendo i turni di sistema (artefatti UI).
    final chat = await model.createChat(systemInstruction: system);
    for (final turn in history) {
      if (turn.role == ChatRole.system) continue;
      await chat.addQueryChunk(
        Message.text(text: turn.text, isUser: turn.role == ChatRole.user),
      );
    }
    await chat.addQueryChunk(Message.text(text: message, isUser: true));
    final response = await chat.generateChatResponse();
    return switch (response) {
      TextResponse(:final token) => token,
      ThinkingResponse(:final content) => content,
      _ => '', // FunctionCall non previsto in chat CBT → guardAiOutput darà il ripiego
    };
  }
}
