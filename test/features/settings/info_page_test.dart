import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/settings/info_page.dart';

void main() {
  testWidgets('mostra missione e disclaimer', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: InfoPage()));
    expect(find.text('Info sul Progetto'), findsWidgets);
    expect(find.textContaining('gratuita'), findsWidgets);
    expect(find.textContaining('non è un servizio medico'), findsOneWidget);
  });
}
