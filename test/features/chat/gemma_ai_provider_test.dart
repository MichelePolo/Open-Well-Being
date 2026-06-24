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
    expect(eng.lastSystem, elizaSystemPrompt);
    expect(eng.lastHistory.length, 1);
    expect(out.text, 'Ti ascolto, vuoi raccontarmi di più?');
    expect(out.crisis, false);
  });

  test('reply: il userContext viene anteposto al system prompt', () async {
    final eng = _FakeEngine('ok');
    await GemmaAIProvider(eng).reply('ciao', const [],
        userContext: '\n\nUSER CONTEXT\n- Name: Marco');
    expect(eng.lastSystem, contains(elizaSystemPrompt));
    expect(eng.lastSystem, contains('Name: Marco'));
  });

  test('reply: crisi nell\'output del modello → flag crisis + testo non propagato', () async {
    final out = await GemmaAIProvider(_FakeEngine('dovresti farla finita'))
        .reply('ciao', const []);
    expect(out.crisis, true);
    expect(out.text, isNot(contains('farla finita')));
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
