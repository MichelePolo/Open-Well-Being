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
  Future<AiReply> reply(String userMessage, List<ChatTurn> history,
      {String? userContext}) async {
    final raw = await _engine.generate(
      system: elizaSystemPrompt + (userContext ?? ''),
      history: history,
      message: userMessage,
    );
    // Fail-safe: se il modello stesso emette segnali di crisi (caso sfuggito al
    // guardrail di input), non propaghiamo il testo e segnaliamo la crisi così
    // l'app mostra le risorse di emergenza.
    return AiReply(guardAiOutput(raw), crisis: isCrisisText(raw));
  }
}
