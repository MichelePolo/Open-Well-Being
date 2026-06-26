import '../schema.dart';
import '../vocab/goal.dart';

/// Pronome / accordo grammaticale scelto dall'utente per come Eliza si rivolge a lui/lei.
enum Pronoun { lui, lei, neutro, nonSpecificato }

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
    this.firstName,
    this.lastName,
    this.birthDate,
    this.pronoun = Pronoun.nonSpecificato,
    this.occupation,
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

  // Dati personali (wizard) — tutti opzionali, solo in locale.
  final String? firstName;
  final String? lastName;
  final DateTime? birthDate;
  final Pronoun pronoun;
  final String? occupation;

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
    String? firstName,
    String? lastName,
    DateTime? birthDate,
    Pronoun? pronoun,
    String? occupation,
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
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      birthDate: birthDate ?? this.birthDate,
      pronoun: pronoun ?? this.pronoun,
      occupation: occupation ?? this.occupation,
    );
  }

  /// Imposta i dati personali consentendo anche di AZZERARLI (null/"" → assente).
  /// Usato da wizard e pagina Profilo, dove "campo vuoto" significa "non fornito".
  UserProfile withPersonalData({
    required String? firstName,
    required String? lastName,
    required DateTime? birthDate,
    required Pronoun pronoun,
    required String? occupation,
  }) {
    String? clean(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();
    return UserProfile(
      userId: userId,
      onboardingCompleted: onboardingCompleted,
      selectedGoals: selectedGoals,
      dailyStreak: dailyStreak,
      lastActiveDate: lastActiveDate,
      notificationsEnabled: notificationsEnabled,
      reminderTime: reminderTime,
      schemaVersion: schemaVersion,
      aiProviderId: aiProviderId,
      firstName: clean(firstName),
      lastName: clean(lastName),
      birthDate: birthDate,
      pronoun: pronoun,
      occupation: clean(occupation),
    );
  }

  /// Età in anni compiuti alla data [now]; null se la data di nascita è assente.
  int? ageInYears(DateTime now) {
    final b = birthDate;
    if (b == null) return null;
    var age = now.year - b.year;
    final hadBirthdayThisYear =
        now.month > b.month || (now.month == b.month && now.day >= b.day);
    if (!hadBirthdayThisYear) age--;
    return age;
  }

  /// True se l'utente è maggiorenne (≥18) alla data [now].
  /// Età ignota (data assente) ⇒ false (fail-safe: niente accesso ai contenuti 18+).
  bool isAdultOn(DateTime now) => (ageInYears(now) ?? -1) >= 18;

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
        'firstName': firstName,
        'lastName': lastName,
        'birthDate': birthDate?.toIso8601String(),
        'pronoun': pronoun.name,
        'occupation': occupation,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        userId: j['userId'] as String,
        onboardingCompleted: j['onboardingCompleted'] as bool,
        selectedGoals: (j['selectedGoals'] as List)
            .map((e) => goalFromName(e as String))
            .whereType<Goal>()
            .toList(),
        dailyStreak: j['dailyStreak'] as int,
        lastActiveDate: j['lastActiveDate'] == null
            ? null
            : DateTime.parse(j['lastActiveDate'] as String),
        notificationsEnabled: j['notificationsEnabled'] as bool,
        reminderTime: j['reminderTime'] as String?,
        schemaVersion: j['schemaVersion'] as int,
        aiProviderId: j['aiProviderId'] as String? ?? 'on_device',
        firstName: j['firstName'] as String?,
        lastName: j['lastName'] as String?,
        birthDate: j['birthDate'] == null
            ? null
            : DateTime.parse(j['birthDate'] as String),
        pronoun: _pronounFromName(j['pronoun'] as String?),
        occupation: j['occupation'] as String?,
      );

  static Pronoun _pronounFromName(String? name) {
    if (name == null) return Pronoun.nonSpecificato;
    return Pronoun.values.firstWhere(
      (p) => p.name == name,
      orElse: () => Pronoun.nonSpecificato,
    );
  }
}
