import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/data/profile_repository.dart';
import 'package:open_well_being/domain/vocab/goal.dart';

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

  test('loadOrCreateGuest crea un profilo ospite la prima volta', () async {
    final p = await repo.loadOrCreateGuest();
    expect(p.userId, 'local_user');
    expect(p.onboardingCompleted, false);
  });

  test('save persiste e loadOrCreateGuest rilegge i goal aggiornati', () async {
    final p = await repo.loadOrCreateGuest();
    await repo.save(p.copyWith(
      onboardingCompleted: true,
      selectedGoals: [Goal.productivity],
    ));
    final reread = await repo.loadOrCreateGuest();
    expect(reread.onboardingCompleted, true);
    expect(reread.selectedGoals, [Goal.productivity]);
  });
}
