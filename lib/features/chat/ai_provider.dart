enum ChatRole { user, livie, system }

class ChatTurn {
  const ChatTurn(this.role, this.text);
  final ChatRole role;
  final String text;
}

/// System prompt per il modello reale (CBT). Vedi docs/design/companion-ai.md.
const String livieSystemPrompt = '''
You are "Livie", an empathetic, supportive, non-judgmental AI well-being companion.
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
