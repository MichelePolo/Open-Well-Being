import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/app_root.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/mood_repository.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late MoodRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_app_root');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('mood_logs');
    repo = MoodRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  testWidgets('profilo nuovo (onboarding non fatto) -> mostra Onboarding', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        appStartProvider.overrideWith((_) async => false),
        moodRepositoryProvider.overrideWithValue(repo),
      ],
      child: const MaterialApp(home: AppRoot()),
    ));
    // prima pump: stato loading; seconda pump: FutureProvider risolto
    await tester.pump();
    await tester.pump();
    expect(find.text('Inizia'), findsOneWidget); // schermata di benvenuto
  });

  testWidgets('onboarding completato -> mostra AppShell', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        appStartProvider.overrideWith((_) async => true),
        moodRepositoryProvider.overrideWithValue(repo),
      ],
      child: const MaterialApp(home: AppRoot()),
    ));
    // prima pump: stato loading; seconda pump: FutureProvider risolto
    await tester.pump();
    await tester.pump();
    expect(find.text('Libreria'), findsWidgets); // bottom nav dell'AppShell
  });
}
