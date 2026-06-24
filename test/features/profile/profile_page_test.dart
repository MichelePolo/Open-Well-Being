import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/profile_repository.dart';
import 'package:open_well_being/domain/models/user_profile.dart';
import 'package:open_well_being/features/profile/profile_page.dart';
import 'package:open_well_being/l10n/app_localizations.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late ProfileRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_profile');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('user_profile');
    repo = ProfileRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  testWidgets('precompila i dati e salva le modifiche', (tester) async {
    await tester.runAsync(() async {
      // profilo iniziale con un nome
      await repo.save(UserProfile.guest().copyWith(firstName: 'Anna'));

      await tester.pumpWidget(ProviderScope(
        overrides: [profileRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('it'),
            home: ProfilePage()),
      ));
      await tester.pump(); // risolve la FutureBuilder
      await tester.pump();

      // il campo nome è precompilato
      expect(find.text('Anna'), findsOneWidget);

      // modifica il nome e salva
      await tester.enterText(find.byType(TextField).first, 'Anna Maria');
      await tester.pump();
      await tester.tap(find.text('Salva'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });

    final reread = await ProfileRepository(box).loadOrCreateGuest();
    expect(reread.firstName, 'Anna Maria');
  });
}
