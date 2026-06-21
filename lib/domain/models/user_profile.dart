import '../schema.dart';
import '../vocab/goal.dart';

class UserProfile {
  const UserProfile({
    required this.userId,
    required this.onboardingCompleted,
    required this.selectedGoals,
    required this.dailyStreak,
    required this.lastActiveDate,
    required this.notificationsEnabled,
    required this.reminderTime,
    required this.schemaVersion,
    this.aiProviderId = 'on_device',
  });

  final String userId;
  final bool onboardingCompleted;
  final List<Goal> selectedGoals;
  final int dailyStreak;
  final DateTime? lastActiveDate;
  final bool notificationsEnabled;
  final String? reminderTime; // "HH:mm"
  final int schemaVersion;
  final String aiProviderId;

  factory UserProfile.guest() => const UserProfile(
        userId: 'local_user',
        onboardingCompleted: false,
        selectedGoals: [],
        dailyStreak: 0,
        lastActiveDate: null,
        notificationsEnabled: true,
        reminderTime: null,
        schemaVersion: kSchemaVersion,
        aiProviderId: 'on_device',
      );

  UserProfile copyWith({
    bool? onboardingCompleted,
    List<Goal>? selectedGoals,
    int? dailyStreak,
    DateTime? lastActiveDate,
    bool? notificationsEnabled,
    String? reminderTime,
    String? aiProviderId,
  }) {
    return UserProfile(
      userId: userId,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      selectedGoals: selectedGoals ?? this.selectedGoals,
      dailyStreak: dailyStreak ?? this.dailyStreak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      schemaVersion: schemaVersion,
      aiProviderId: aiProviderId ?? this.aiProviderId,
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'onboardingCompleted': onboardingCompleted,
        'selectedGoals': selectedGoals.map((g) => g.name).toList(),
        'dailyStreak': dailyStreak,
        'lastActiveDate': lastActiveDate?.toIso8601String(),
        'notificationsEnabled': notificationsEnabled,
        'reminderTime': reminderTime,
        'schemaVersion': schemaVersion,
        'aiProviderId': aiProviderId,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        userId: j['userId'] as String,
        onboardingCompleted: j['onboardingCompleted'] as bool,
        selectedGoals: (j['selectedGoals'] as List)
            .map((e) => Goal.values.byName(e as String))
            .toList(),
        dailyStreak: j['dailyStreak'] as int,
        lastActiveDate: j['lastActiveDate'] == null
            ? null
            : DateTime.parse(j['lastActiveDate'] as String),
        notificationsEnabled: j['notificationsEnabled'] as bool,
        reminderTime: j['reminderTime'] as String?,
        schemaVersion: j['schemaVersion'] as int,
        aiProviderId: j['aiProviderId'] as String? ?? 'on_device',
      );
}
