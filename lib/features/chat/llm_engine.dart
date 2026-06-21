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
