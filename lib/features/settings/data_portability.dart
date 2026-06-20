import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/habit_repository.dart';
import '../../data/mood_repository.dart';
import '../../data/profile_repository.dart';

class DataPortabilityService {
  DataPortabilityService(this._mood, this._habit, this._profile);
  final MoodRepository _mood;
  final HabitRepository _habit;
  final ProfileRepository _profile;

  Future<String> exportToJson() async {
    final profile = await _profile.loadOrCreateGuest();
    final moods = _mood
        .getInRange(DateTime.utc(1970), DateTime.utc(9999))
        .map((m) => m.toJson())
        .toList();
    final habits = _habit.getAll().map((h) => h.toJson()).toList();
    return jsonEncode({
      'profile': profile.toJson(),
      'moods': moods,
      'habits': habits,
    });
  }

  Future<void> deleteAll() async {
    await _mood.clear();
    await _habit.clear();
    await _profile.clear();
  }
}

final dataPortabilityProvider = Provider<DataPortabilityService>(
  (ref) => DataPortabilityService(
    ref.read(moodRepositoryProvider),
    ref.read(habitRepositoryProvider),
    ref.read(profileRepositoryProvider),
  ),
);
