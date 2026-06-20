import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/profile_repository.dart';
import 'package:open_well_being/features/onboarding/onboarding_flow.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late ProfileRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_onb');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('user_profile');
    repo = ProfileRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  testWidgets('completa l\'onboarding salva il profilo come ospite', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(repo),
        // override appStartProvider per evitare che ref.invalidate() in _finish()
        // avvii operazioni async reali nel contesto fake-async del widget test
        appStartProvider.overrideWith((_) async => false),
      ],
      child: const MaterialApp(home: OnboardingFlow()),
    ));

    // Step 1: Benvenuto -> Inizia
    await tester.tap(find.text('Inizia'));
    await tester.pumpAndSettle();

    // Step 2: scegli un obiettivo -> Continua
    await tester.tap(find.text('Ansia'));
    await tester.tap(find.text('Continua'));
    await tester.pumpAndSettle();

    // Step 3: Continua come ospite
    // save() aggiorna _cache sincronamente; il flush Hive va in root zone (non FakeAsync)
    await tester.tap(find.text('Continua come ospite'));
    await tester.pump();
    await tester.pump();

    final profile = await repo.loadOrCreateGuest();
    expect(profile.onboardingCompleted, true);
    expect(profile.userId, 'local_user');
    expect(profile.selectedGoals, isNotEmpty);
  });
}
