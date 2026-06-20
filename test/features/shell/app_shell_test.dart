import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/shell/app_shell.dart';

void main() {
  Widget harness() => const MaterialApp(home: AppShell());

  testWidgets('mostra 3 tab e parte dalla Home', (tester) async {
    await tester.pumpWidget(harness());
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Chat'), findsWidgets);
    expect(find.text('Libreria'), findsWidgets);
    // Body iniziale = Home
    expect(find.text('Home', skipOffstage: false), findsWidgets);
  });

  testWidgets('toccando Libreria cambia il body', (tester) async {
    await tester.pumpWidget(harness());
    await tester.tap(find.text('Libreria'));
    await tester.pumpAndSettle();
    expect(find.text('Contenuto: Libreria'), findsOneWidget);
  });

  testWidgets('header ha le icone Profilo e Statistiche (con tooltip)', (tester) async {
    await tester.pumpWidget(harness());
    expect(find.byTooltip('Profilo'), findsOneWidget);
    expect(find.byTooltip('Statistiche'), findsOneWidget);
  });
}
