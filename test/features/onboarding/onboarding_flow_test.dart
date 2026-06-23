import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/l10n/app_localizations.dart';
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

  testWidgets('completa onboarding e PERSISTE il profilo ospite', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [profileRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
home: OnboardingFlow()),
      ));
      await tester.tap(find.text('Inizia'));
      await tester.pump();
      await tester.tap(find.text('Ansia'));
      await tester.tap(find.text('Continua'));
      await tester.pump();
      await tester.tap(find.text('Continua come ospite'));
      await tester.pump();
      // lascia completare l'I/O reale di Hive (save) fuori da FakeAsync
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });

    // Verifica la persistenza da una NUOVA istanza sullo stesso box
    final reread = await ProfileRepository(box).loadOrCreateGuest();
    expect(reread.onboardingCompleted, true);
    expect(reread.userId, 'local_user');
    expect(reread.selectedGoals, isNotEmpty);
  });
}
