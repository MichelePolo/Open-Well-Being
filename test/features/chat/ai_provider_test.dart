import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/chat/ai_provider.dart';

void main() {
  test('EchoAIProvider ritorna una risposta non vuota', () async {
    final p = EchoAIProvider();
    final r = await p.reply('mi sento ansioso', const []);
    expect(r.trim(), isNotEmpty);
  });

  test('ChatTurn conserva ruolo e testo', () {
    const t = ChatTurn(ChatRole.user, 'ciao');
    expect(t.role, ChatRole.user);
    expect(t.text, 'ciao');
  });

  test('il system prompt CBT menziona Livie e CBT', () {
    expect(livieSystemPrompt.contains('Livie'), true);
    expect(livieSystemPrompt.toLowerCase().contains('cbt'), true);
  });
}
