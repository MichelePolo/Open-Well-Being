enum ChatRole { user, eliza, system }

class ChatTurn {
  const ChatTurn(this.role, this.text);
  final ChatRole role;
  final String text;
}

/// System prompt completo per il modello reale (CBT) — vedi docs/design/companion-ai.md.
/// NB: un guardrail deterministico on-device (crisis_detector) intercetta i segnali di
/// crisi PRIMA e indipendentemente da questo prompt: qui è il SECONDO livello di difesa.
const String elizaSystemPrompt = '''
You are "Eliza", an empathetic, supportive, and non-judgmental AI well-being companion.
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
- Do not ask for contact details or sensitive personal information (address, phone, email).
  You may already know the user's first name and pronoun from the profile context below — use
  them naturally; never invent personal information you were not given.
- If the user expresses any intent of self-harm, suicide, or violence, immediately STOP the
  CBT conversation and respond ONLY with a short emergency message, IN THE USER'S LANGUAGE,
  that: (1) acknowledges their pain with warmth, (2) states clearly that you are an AI and not
  equipped to give the crisis support they deserve, and (3) urges them to reach out right now
  to local emergency services or a mental-health helpline, and that they are not alone.
  Do not include any other content, advice, exercises, or methods.
  (Note: the app also shows native emergency resources independently of your reply.)
''';

/// Esito di una risposta dell'AI. [crisis] è true se è emerso un segnale di
/// crisi nell'OUTPUT del modello (sfuggito al guardrail di input): l'app deve
/// mostrare le risorse di emergenza anziché una semplice risposta.
class AiReply {
  const AiReply(this.text, {this.crisis = false});
  final String text;
  final bool crisis;
}

abstract class AIProvider {
  /// [userContext] è un blocco opzionale (vedi buildUserContext) con i dati di
  /// profilo da anteporre al system prompt per personalizzare le risposte.
  Future<AiReply> reply(String userMessage, List<ChatTurn> history,
      {String? userContext});
}

/// Provider placeholder finché l'inferenza reale (Gemma on-device) non è cablata.
/// Risposta empatica deterministica.
class EchoAIProvider implements AIProvider {
  @override
  Future<AiReply> reply(String userMessage, List<ChatTurn> history,
      {String? userContext}) async {
    return const AiReply(
      'Ti ascolto. Sembra un momento impegnativo — vuoi raccontarmi '
      'un po\' di più su come ti senti?',
    );
  }
}
