import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/data/profile_repository.dart';
import 'package:open_well_being/domain/models/mood_entry.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/features/settings/data_portability.dart';

void main() {
  late Directory tmp;
  late Box<String> moodBox, habitBox, profileBox;
  late DataPortabilityService svc;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_dp');
    Hive.init(tmp.path);
    moodBox = await Hive.openBox<String>('mood_logs');
    habitBox = await Hive.openBox<String>('habit_tracker');
    profileBox = await Hive.openBox<String>('user_profile');
    svc = DataPortabilityService(
      MoodRepository(moodBox), HabitRepository(habitBox), ProfileRepository(profileBox));
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  test('exportToJson include i mood salvati', () async {
    await MoodRepository(moodBox).add(MoodEntry.create(moodScore: MoodScore.good));
    final json = await svc.exportToJson();
    final map = jsonDecode(json) as Map<String, dynamic>;
    expect(map.containsKey('moods'), true);
    expect((map['moods'] as List).length, 1);
    expect(map.containsKey('profile'), true);
    expect(map.containsKey('habits'), true);
  });

  test('deleteAll svuota tutti i box', () async {
    await MoodRepository(moodBox).add(MoodEntry.create(moodScore: MoodScore.bad));
    await ProfileRepository(profileBox).loadOrCreateGuest(); // crea profilo
    await svc.deleteAll();
    expect(moodBox.isEmpty, true);
    expect(habitBox.isEmpty, true);
    expect(profileBox.isEmpty, true);
  });
}
