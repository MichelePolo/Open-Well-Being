import '../vocab/habit_enums.dart';

class Habit {
  const Habit({
    required this.habitId,
    required this.title,
    required this.category,
    required this.frequency,
    required this.daysOfWeek,
    required this.createdAt,
    required this.reminderEnabled,
    required this.reminderTime,
    required this.history,
    required this.schemaVersion,
  });

  final String habitId;
  final String title;
  final HabitCategory category;
  final HabitFrequency frequency;
  final Set<int> daysOfWeek; // 1=lun ... 7=dom (usato se frequency == custom)
  final DateTime createdAt;
  final bool reminderEnabled;
  final String? reminderTime; // "HH:mm"
  final Map<String, bool> history; // "yyyy-MM-dd" -> completata
  final int schemaVersion;

  Habit copyWith({
    String? title,
    HabitCategory? category,
    HabitFrequency? frequency,
    Set<int>? daysOfWeek,
    bool? reminderEnabled,
    String? reminderTime,
    Map<String, bool>? history,
  }) {
    return Habit(
      habitId: habitId,
      title: title ?? this.title,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      createdAt: createdAt,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      history: history ?? this.history,
      schemaVersion: schemaVersion,
    );
  }

  Map<String, dynamic> toJson() => {
        'habitId': habitId,
        'title': title,
        'category': category.name,
        'frequency': frequency.name,
        'daysOfWeek': daysOfWeek.toList(),
        'createdAt': createdAt.toIso8601String(),
        'reminderEnabled': reminderEnabled,
        'reminderTime': reminderTime,
        'history': history,
        'schemaVersion': schemaVersion,
      };

  factory Habit.fromJson(Map<String, dynamic> j) => Habit(
        habitId: j['habitId'] as String,
        title: j['title'] as String,
        category: HabitCategory.values.byName(j['category'] as String),
        frequency: HabitFrequency.values.byName(j['frequency'] as String),
        daysOfWeek: (j['daysOfWeek'] as List).map((e) => e as int).toSet(),
        createdAt: DateTime.parse(j['createdAt'] as String),
        reminderEnabled: j['reminderEnabled'] as bool,
        reminderTime: j['reminderTime'] as String?,
        history: (j['history'] as Map).map((k, v) => MapEntry(k as String, v as bool)),
        schemaVersion: j['schemaVersion'] as int,
      );
}
