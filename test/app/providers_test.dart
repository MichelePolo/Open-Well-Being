import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/profile_repository.dart';

void main() {
  late Directory tmp;
  late Box<String> box;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_providers');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('user_profile');
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  test('profileRepositoryProvider senza override lancia UnimplementedError', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(() => container.read(profileRepositoryProvider), throwsUnimplementedError);
  });

  test('appStartProvider riflette onboardingCompleted del profilo', () async {
    final repo = ProfileRepository(box);
    final saved = (await repo.loadOrCreateGuest()).copyWith(onboardingCompleted: true);
    await repo.save(saved);

    final container = ProviderContainer(overrides: [
      profileRepositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);

    final completed = await container.read(appStartProvider.future);
    expect(completed, true);
  });
}
