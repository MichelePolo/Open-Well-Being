import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/main.dart';

void main() {
  testWidgets('app costruisce senza eccezioni', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [appStartProvider.overrideWith((ref) async => true)],
      child: const OpenWellBeingApp(),
    ));
    await tester.pump();
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
