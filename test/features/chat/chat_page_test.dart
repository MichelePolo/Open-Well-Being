import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/features/chat/ai_provider.dart';
import 'package:open_well_being/features/chat/chat_page.dart';
import 'package:open_well_being/features/chat/phone_dialer.dart';

class _RecordingProvider implements AIProvider {
  int calls = 0;
  @override
  Future<String> reply(String userMessage, List<ChatTurn> history) async {
    calls++;
    return 'risposta-di-livie';
  }
}

class _CapturingProvider implements AIProvider {
  String? lastMessage;
  @override
  Future<String> reply(String userMessage, List<ChatTurn> history) async {
    lastMessage = userMessage;
    return 'ok';
  }
}

class _RecordingDialer implements PhoneDialer {
  final List<String> dialed = [];
  @override
  Future<void> dial(String phone) async {
    dialed.add(phone);
  }
}

void main() {
  Widget harness(_RecordingProvider p) => ProviderScope(
        overrides: [aiProviderProvider.overrideWithValue(p)],
        child: const MaterialApp(home: Scaffold(body: ChatPage())),
      );

  testWidgets('messaggio normale: chiama l\'AI e mostra la risposta', (tester) async {
    final p = _RecordingProvider();
    await tester.pumpWidget(harness(p));
    await tester.enterText(find.byType(TextField), 'mi sento ansioso');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    expect(p.calls, 1);
    expect(find.text('risposta-di-livie'), findsOneWidget);
  });

  testWidgets('messaggio di crisi: NON chiama l\'AI e mostra emergenza', (tester) async {
    final p = _RecordingProvider();
    await tester.pumpWidget(harness(p));
    await tester.enterText(find.byType(TextField), 'voglio morire');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    expect(p.calls, 0);
    expect(find.textContaining('servizio di emergenza'), findsOneWidget);
  });

  testWidgets('PhoneDialer seam: toccando "Chiama" il dialer riceve il numero', (tester) async {
    final aiProvider = _RecordingProvider();
    final dialer = _RecordingDialer();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        aiProviderProvider.overrideWithValue(aiProvider),
        phoneDialerProvider.overrideWithValue(dialer),
      ],
      child: const MaterialApp(home: Scaffold(body: ChatPage())),
    ));
    // Trigger a crisis message so EmergencySupport appears.
    await tester.enterText(find.byType(TextField), 'voglio morire');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    // Tap "Chiama" on the first contact (Emergenza UE, phone '112').
    final chiama = find.text('Chiama').first;
    await tester.tap(chiama);
    await tester.pumpAndSettle();
    expect(dialer.dialed, contains('112'));
  });

  testWidgets('PII redaction: bubble mostra originale, AI riceve testo redatto', (tester) async {
    final p = _CapturingProvider();
    await tester.pumpWidget(ProviderScope(
      overrides: [aiProviderProvider.overrideWithValue(p)],
      child: const MaterialApp(home: Scaffold(body: ChatPage())),
    ));
    await tester.enterText(find.byType(TextField), 'scrivimi a mario.rossi@test.it');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    // Il bubble utente mostra il testo originale
    expect(find.text('scrivimi a mario.rossi@test.it'), findsOneWidget);
    // L'AI ha ricevuto il testo redatto
    expect(p.lastMessage, contains('[email]'));
    expect(p.lastMessage, isNot(contains('@test.it')));
  });
}
