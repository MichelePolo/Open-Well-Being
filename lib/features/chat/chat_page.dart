import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import 'ai_provider.dart';
import 'crisis_detector.dart';
import 'emergency.dart';
import 'phone_dialer.dart';
import 'pii_redactor.dart';

class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final TextEditingController _input = TextEditingController();
  final List<ChatTurn> _turns = [];
  bool _crisis = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();

    // GUARDRAIL: prima di tutto.
    if (isCrisisText(text)) {
      setState(() {
        _turns.add(const ChatTurn(ChatRole.system,
            'Sembra che tu stia attraversando un momento molto difficile.'));
        _crisis = true;
      });
      return; // NON chiamare l'AI.
    }

    // Storia = SOLO i turni precedenti (redatti), senza il messaggio corrente.
    final safeHistory = [
      for (final t in _turns) ChatTurn(t.role, redactPii(t.text)),
    ];
    setState(() => _turns.add(ChatTurn(ChatRole.user, text))); // mostra l'originale
    final safeMessage = redactPii(text);
    final reply = await ref.read(aiProviderProvider).reply(safeMessage, safeHistory);
    if (!mounted) return;
    setState(() => _turns.add(ChatTurn(ChatRole.livie, reply)));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (final t in _turns)
                Align(
                  alignment: t.role == ChatRole.user
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(t.text),
                    ),
                  ),
                ),
              if (_crisis) ...[
                const SizedBox(height: 8),
                EmergencySupport(
                  onCall: (phone) => ref.read(phoneDialerProvider).dial(phone),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  decoration: const InputDecoration(
                    hintText: 'Scrivi a Livie…',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              IconButton(icon: const Icon(Icons.send), onPressed: _send),
            ],
          ),
        ),
      ],
    );
  }
}
