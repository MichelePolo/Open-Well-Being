import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/core/util/dates.dart';
import 'package:open_well_being/data/habit_repository.dart';
import 'package:open_well_being/domain/models/habit.dart';
import 'package:open_well_being/domain/schema.dart';
import 'package:open_well_being/domain/vocab/habit_enums.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late HabitRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_habit');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('habit_tracker');
    repo = HabitRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  Habit newHabit(String id) => Habit(
        habitId: id,
        title: 'Meditazione',
        category: HabitCategory.mentalHealth,
        frequency: HabitFrequency.daily,
        daysOfWeek: const {},
        createdAt: DateTime.utc(2026, 6, 1),
        reminderEnabled: false,
        reminderTime: null,
        history: const {},
        schemaVersion: kSchemaVersion,
      );

  test('dateKey formatta yyyy-MM-dd con zero padding', () {
    expect(dateKey(DateTime.utc(2026, 6, 5)), '2026-06-05');
  });

  test('upsert + getAll/getById', () async {
    await repo.upsert(newHabit('h1'));
    expect(repo.getAll().length, 1);
    expect(repo.getById('h1')!.title, 'Meditazione');
  });

  test('setCompletion aggiorna la history', () async {
    await repo.upsert(newHabit('h1'));
    await repo.setCompletion('h1', DateTime.utc(2026, 6, 20), true);
    expect(repo.getById('h1')!.history['2026-06-20'], true);
  });

  test('setCompletion lancia se l\'abitudine non esiste', () async {
    expect(
      () => repo.setCompletion('ignoto', DateTime.utc(2026, 6, 20), true),
      throwsStateError,
    );
  });

  test('currentStreak conta i giorni consecutivi fino a today', () async {
    await repo.upsert(newHabit('h1'));
    final today = DateTime.utc(2026, 6, 20);
    await repo.setCompletion('h1', today, true);
    await repo.setCompletion('h1', today.subtract(const Duration(days: 1)), true);
    await repo.setCompletion('h1', today.subtract(const Duration(days: 2)), false);
    await repo.setCompletion('h1', today.subtract(const Duration(days: 3)), true);

    expect(repo.currentStreak(repo.getById('h1')!, today: today), 2);
  });
}
