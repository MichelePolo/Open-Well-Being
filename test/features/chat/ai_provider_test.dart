import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/chat/ai_provider.dart';

void main() {
  test('EchoAIProvider ritorna una risposta non vuota', () async {
    final p = EchoAIProvider();
    final r = await p.reply('mi sento ansioso', const []);
    expect(r.text.trim(), isNotEmpty);
    expect(r.crisis, false);
  });

  test('ChatTurn conserva ruolo e testo', () {
    const t = ChatTurn(ChatRole.user, 'ciao');
    expect(t.role, ChatRole.user);
    expect(t.text, 'ciao');
  });

  test('il system prompt CBT menziona Eliza e CBT', () {
    expect(elizaSystemPrompt.contains('Eliza'), true);
    expect(elizaSystemPrompt.toLowerCase().contains('cbt'), true);
  });

  test('elizaSystemPrompt contiene le clausole di sicurezza obbligatorie', () {
    final p = elizaSystemPrompt.toLowerCase();
    expect(p.contains('not a doctor') || p.contains('not a doctor,'), true);
    expect(p, contains('crisis'));
    expect(p.contains("user's language"), true);              // A4
    expect(p.contains('diagnos'), true);                       // A5 (diagnose/diagnosis)
    expect(p.contains('medication') || p.contains('dosage'), true); // A5
    expect(p.contains('personally identifying') || p.contains('personal information'), true); // A6
    expect(p.contains('self-harm') || p.contains('suicide'), true);
  });
}
