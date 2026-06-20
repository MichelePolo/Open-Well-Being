import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/domain/vocab/mood_score.dart';
import 'package:open_well_being/domain/vocab/trigger_tag.dart';
import 'package:open_well_being/domain/vocab/goal.dart';
import 'package:open_well_being/domain/vocab/habit_enums.dart';

void main() {
  test('MoodScore mappa valore <-> enum', () {
    expect(MoodScore.bad.value, 1);
    expect(MoodScore.amazing.value, 5);
    expect(MoodScore.fromValue(3), MoodScore.neutral);
  });

  test('MoodScore.fromValue rifiuta valori fuori scala', () {
    expect(() => MoodScore.fromValue(0), throwsArgumentError);
  });

  test('TriggerTag e Goal sono serializzabili via name', () {
    expect(TriggerTag.values.byName('sleep'), TriggerTag.sleep);
    expect(Goal.values.byName('reduceAnxiety'), Goal.reduceAnxiety);
  });

  test('Habit enums esistono', () {
    expect(HabitCategory.values.byName('rest'), HabitCategory.rest);
    expect(HabitFrequency.values.byName('daily'), HabitFrequency.daily);
  });
}
