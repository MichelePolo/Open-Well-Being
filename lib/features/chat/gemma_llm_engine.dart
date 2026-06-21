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

  /// Allinea lo stato al disco: se il modello è già scaricato → ready.
  /// Da chiamare all'avvio per evitare un nuovo download dopo un riavvio.
  Future<void> refreshStatus() async {
    try {
      if (await FlutterGemma.isModelInstalled(modelFilename)) {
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
      final already = await FlutterGemma.isModelInstalled(modelFilename);
      if (!already) {
        await FlutterGemma.installModel(modelType: ModelType.gemmaIt)
            .fromNetwork(modelUrl)
            .withProgress((p) => onProgress?.call(p / 100.0))
            .install();
      } else {
        onProgress?.call(1.0);
      }
      _status = LlmModelStatus.ready;
    } catch (_) {
      _status = LlmModelStatus.error;
      rethrow;
    }
  }

  Future<InferenceModel> _activeModel() async =>
      _model ??= await FlutterGemma.getActiveModel(maxTokens: maxTokens);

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
