import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/l10n/app_localizations.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/features/chat/ai_provider.dart';
import 'package:open_well_being/features/chat/chat_page.dart';
import 'package:open_well_being/features/chat/gemma_model_controller.dart';
import 'package:open_well_being/features/chat/llm_engine.dart';
import 'package:open_well_being/features/chat/phone_dialer.dart';
import 'package:open_well_being/domain/models/user_profile.dart';

/// Forza lo stato del modello a "pronto" (default sarebbe absent → input disabilitato).
class _ReadyModel extends GemmaModelController {
  @override
  GemmaModelState build() =>
      const GemmaModelState(status: LlmModelStatus.ready, progress: 1);
}

final _modelReady = gemmaModelControllerProvider.overrideWith(_ReadyModel.new);

/// Profilo maggiorenne: sblocca il gate età della chat.
final _adultProfile = UserProfile.guest().copyWith(birthDate: DateTime(1990, 1, 1));
final _adult = currentProfileProvider
    .overrideWith((ref) => SynchronousFuture<UserProfile>(_adultProfile));

class _RecordingProvider implements AIProvider {
  int calls = 0;
  @override
  Future<AiReply> reply(String userMessage, List<ChatTurn> history, {String? userContext}) async {
    calls++;
    return const AiReply('risposta-di-eliza');
  }
}

class _CapturingProvider implements AIProvider {
  String? lastMessage;
  List<ChatTurn> lastHistory = const [];
  @override
  Future<AiReply> reply(String userMessage, List<ChatTurn> history, {String? userContext}) async {
    lastMessage = userMessage;
    lastHistory = history;
    return const AiReply('ok');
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
        overrides: [aiProviderProvider.overrideWithValue(p), _modelReady, _adult],
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: Scaffold(body: ChatPage())),
      );

  testWidgets('messaggio normale: chiama l\'AI e mostra la risposta', (tester) async {
    final p = _RecordingProvider();
    await tester.pumpWidget(harness(p));
    await tester.enterText(find.byType(TextField), 'mi sento ansioso');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    expect(p.calls, 1);
    expect(find.text('risposta-di-eliza'), findsOneWidget);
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
        _modelReady,
        _adult,
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: Scaffold(body: ChatPage())),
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
      overrides: [aiProviderProvider.overrideWithValue(p), _modelReady, _adult],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: Scaffold(body: ChatPage())),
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

  testWidgets('il messaggio corrente NON è duplicato nella history', (tester) async {
    final rec = _CapturingProvider();
    await tester.pumpWidget(ProviderScope(
      overrides: [aiProviderProvider.overrideWithValue(rec), _modelReady, _adult],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: Scaffold(body: ChatPage())),
    ));
    await tester.enterText(find.byType(TextField), 'primo');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'secondo');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(rec.lastMessage, 'secondo');
    // history = turni precedenti: deve contenere 'primo' ma NON il corrente 'secondo'
    final texts = rec.lastHistory.map((t) => t.text).toList();
    expect(texts.contains('primo'), true);
    expect(texts.contains('secondo'), false);
  });

  testWidgets('la history inviata all\'AI è redatta', (tester) async {
    final rec = _CapturingProvider();
    await tester.pumpWidget(ProviderScope(
      overrides: [aiProviderProvider.overrideWithValue(rec), _modelReady, _adult],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: Scaffold(body: ChatPage())),
    ));
    await tester.enterText(find.byType(TextField), 'scrivimi a mario@test.it');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ciao');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    final joined = rec.lastHistory.map((t) => t.text).join(' | ');
    expect(joined.contains('[email]'), true);
    expect(joined.contains('mario@test.it'), false);
  });

  testWidgets('durante la generazione mostra "sta scrivendo" e disabilita l\'invio',
      (tester) async {
    final completer = Completer<AiReply>();
    await tester.pumpWidget(ProviderScope(
      overrides: [aiProviderProvider.overrideWithValue(_DelayedProvider(completer)), _modelReady, _adult],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: Scaffold(body: ChatPage())),
    ));
    await tester.enterText(find.byType(TextField), 'ciao');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pump(); // avvia la generazione (non completata)

    expect(find.text('Eliza sta scrivendo…'), findsOneWidget);
    // invio disabilitato durante la generazione
    final sendBtn = tester.widget<IconButton>(
      find.ancestor(of: find.byIcon(Icons.send), matching: find.byType(IconButton)),
    );
    expect(sendBtn.onPressed, isNull);

    completer.complete(const AiReply('risposta finale'));
    await tester.pumpAndSettle();
    expect(find.text('Eliza sta scrivendo…'), findsNothing);
    expect(find.text('risposta finale'), findsOneWidget);
  });

  testWidgets('modello assente: invita a scaricare e NON chiama l\'AI',
      (tester) async {
    final p = _RecordingProvider();
    // Nessun override del modello → stato di default "absent".
    await tester.pumpWidget(ProviderScope(
      overrides: [aiProviderProvider.overrideWithValue(p), _adult],
      child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('it'),
          home: Scaffold(body: ChatPage())),
    ));
    await tester.pump();

    // Invito a scaricare il modello.
    expect(find.text('Scarica modello AI'), findsOneWidget);
    // Input disabilitato.
    final tf = tester.widget<TextField>(find.byType(TextField));
    expect(tf.enabled, false);
    // Invio disabilitato.
    final sendBtn = tester.widget<IconButton>(
      find.ancestor(
          of: find.byIcon(Icons.send), matching: find.byType(IconButton)),
    );
    expect(sendBtn.onPressed, isNull);
    // L'AI non è stata chiamata.
    expect(p.calls, 0);
  });

  testWidgets('GATE: minorenne → chat bloccata, niente input', (tester) async {
    final minor = currentProfileProvider.overrideWith((ref) =>
        SynchronousFuture<UserProfile>(
            UserProfile.guest().copyWith(birthDate: DateTime(2015, 1, 1))));
    await tester.pumpWidget(ProviderScope(
      overrides: [aiProviderProvider.overrideWithValue(_RecordingProvider()), _modelReady, minor],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
        home: Scaffold(body: ChatPage())),
    ));
    await tester.pump();
    expect(find.text('Chat riservata ai maggiorenni'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('GATE: data di nascita assente → invito a inserirla, niente input',
      (tester) async {
    final unknown = currentProfileProvider.overrideWith(
        (ref) => SynchronousFuture<UserProfile>(UserProfile.guest()));
    await tester.pumpWidget(ProviderScope(
      overrides: [aiProviderProvider.overrideWithValue(_RecordingProvider()), _modelReady, unknown],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
        home: Scaffold(body: ChatPage())),
    ));
    await tester.pump();
    expect(find.text('Inserisci data di nascita'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('ogni risposta di Eliza ha "Segnala" → apre il dialog (policy GenAI)',
      (tester) async {
    final p = _RecordingProvider();
    await tester.pumpWidget(harness(p));
    await tester.enterText(find.byType(TextField), 'ciao');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    // L'azione "Segnala" compare solo sotto la risposta di Eliza (non lato utente).
    expect(find.text('Segnala'), findsOneWidget);
    await tester.tap(find.text('Segnala'));
    await tester.pumpAndSettle();
    expect(find.text('Segnala risposta'), findsOneWidget);
    expect(find.text('Invia segnalazione'), findsOneWidget);
    expect(find.text('Contenuto offensivo o inappropriato'), findsOneWidget);
  });

}

class _DelayedProvider implements AIProvider {
  _DelayedProvider(this._completer);
  final Completer<AiReply> _completer;
  @override
  Future<AiReply> reply(String userMessage, List<ChatTurn> history, {String? userContext}) => _completer.future;
}
