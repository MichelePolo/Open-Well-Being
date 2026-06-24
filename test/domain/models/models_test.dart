import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/domain/models/user_profile.dart';
import 'package:open_well_being/domain/models/mood_entry.dart';
import 'package:open_well_being/domain/models/habit.dart';
import 'package:open_well_being/domain/schema.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/domain/vocab/trigger_tag.dart';
import 'package:open_well_being/domain/vocab/goal.dart';
import 'package:open_well_being/domain/vocab/habit_enums.dart';

void main() {
  test('UserProfile.guest ha valori di default sensati', () {
    final p = UserProfile.guest();
    expect(p.userId, 'local_user');
    expect(p.onboardingCompleted, false);
    expect(p.selectedGoals, isEmpty);
    expect(p.schemaVersion, kSchemaVersion);
  });

  test('UserProfile round-trip JSON', () {
    final p = UserProfile.guest().copyWith(
      onboardingCompleted: true,
      selectedGoals: [Goal.reduceAnxiety, Goal.betterSleep],
      reminderTime: '21:30',
    );
    final back = UserProfile.fromJson(p.toJson());
    expect(back.onboardingCompleted, true);
    expect(back.selectedGoals, [Goal.reduceAnxiety, Goal.betterSleep]);
    expect(back.reminderTime, '21:30');
  });

  test('MoodEntry.create genera id UUID non vuoto e timestamp', () {
    final e = MoodEntry.create(
      moodScore: MoodScore.no,
      triggers: [TriggerTag.work, TriggerTag.health],
      journalNote: 'giornata pesante',
    );
    expect(e.logId, isNotEmpty);
    expect(e.logId, isNot('mood'));
    expect(e.moodScore, MoodScore.no);
    expect(e.triggers, [TriggerTag.work, TriggerTag.health]);
  });

  test('MoodEntry round-trip JSON', () {
    final e = MoodEntry.create(moodScore: MoodScore.good, triggers: [TriggerTag.freeTime]);
    final back = MoodEntry.fromJson(e.toJson());
    expect(back.logId, e.logId);
    expect(back.moodScore, MoodScore.good);
    expect(back.triggers, [TriggerTag.freeTime]);
  });

  test('Habit round-trip JSON con history', () {
    final h = Habit(
      habitId: 'h1',
      title: 'Meditazione 5 min',
      category: HabitCategory.mentalHealth,
      frequency: HabitFrequency.daily,
      daysOfWeek: const {},
      createdAt: DateTime.utc(2026, 6, 15),
      reminderEnabled: true,
      reminderTime: '14:00',
      history: const {'2026-06-16': true, '2026-06-17': false},
      schemaVersion: kSchemaVersion,
    );
    final back = Habit.fromJson(h.toJson());
    expect(back.title, 'Meditazione 5 min');
    expect(back.category, HabitCategory.mentalHealth);
    expect(back.history['2026-06-16'], true);
    expect(back.history['2026-06-17'], false);
  });

  test('MoodEntry porta schemaVersion (default kSchemaVersion) e round-trip', () {
    final e = MoodEntry.create(moodScore: MoodScore.good);
    expect(e.schemaVersion, kSchemaVersion);
    final back = MoodEntry.fromJson(e.toJson());
    expect(back.schemaVersion, kSchemaVersion);
  });

  test('MoodEntry.fromJson defaulta schemaVersion=1 se assente (retrocompat)', () {
    final legacy = {
      'logId': 'x',
      'timestamp': DateTime.utc(2026, 6, 20).toIso8601String(),
      'moodScore': 4,
      'triggers': <String>[],
      'journalNote': null,
      'sentimentAnalyzed': null,
    };
    final e = MoodEntry.fromJson(legacy);
    expect(e.schemaVersion, 1);
  });

  test('MoodEntry.copyWith mantiene logId/timestamp e aggiorna i campi', () {
    final e = MoodEntry.create(moodScore: MoodScore.no);
    final c = e.copyWith(triggers: [TriggerTag.work], journalNote: 'nota');
    expect(c.logId, e.logId);
    expect(c.timestamp, e.timestamp);
    expect(c.triggers, [TriggerTag.work]);
    expect(c.journalNote, 'nota');
    expect(c.moodScore, MoodScore.no);
  });

  test('UserProfile aiProviderId default on_device + round-trip', () {
    final p = UserProfile.guest();
    expect(p.aiProviderId, 'on_device');
    final c = p.copyWith(aiProviderId: 'byo_key');
    expect(UserProfile.fromJson(c.toJson()).aiProviderId, 'byo_key');
  });

  test('UserProfile.fromJson defaulta aiProviderId se assente', () {
    final legacy = UserProfile.guest().toJson()..remove('aiProviderId');
    expect(UserProfile.fromJson(legacy).aiProviderId, 'on_device');
  });

  test('UserProfile dati personali: default + round-trip', () {
    final g = UserProfile.guest();
    expect(g.firstName, isNull);
    expect(g.pronoun, Pronoun.nonSpecificato);
    final p = g.copyWith(
      firstName: 'Marco',
      lastName: 'Rossi',
      birthDate: DateTime(1990, 3, 12),
      pronoun: Pronoun.lui,
      occupation: 'insegnante',
    );
    final back = UserProfile.fromJson(p.toJson());
    expect(back.firstName, 'Marco');
    expect(back.lastName, 'Rossi');
    expect(back.birthDate, DateTime(1990, 3, 12));
    expect(back.pronoun, Pronoun.lui);
    expect(back.occupation, 'insegnante');
  });

  test('UserProfile.fromJson retro-compat: campi personali assenti → default', () {
    final legacy = UserProfile.guest().toJson()
      ..remove('firstName')
      ..remove('birthDate')
      ..remove('pronoun')
      ..remove('occupation');
    final u = UserProfile.fromJson(legacy);
    expect(u.firstName, isNull);
    expect(u.birthDate, isNull);
    expect(u.pronoun, Pronoun.nonSpecificato);
  });

  test('withPersonalData pulisce stringhe vuote → null', () {
    final p = UserProfile.guest().withPersonalData(
      firstName: '  Anna  ',
      lastName: '',
      birthDate: null,
      pronoun: Pronoun.lei,
      occupation: '   ',
    );
    expect(p.firstName, 'Anna'); // trim
    expect(p.lastName, isNull); // vuoto → null
    expect(p.occupation, isNull);
    expect(p.pronoun, Pronoun.lei);
  });
}
