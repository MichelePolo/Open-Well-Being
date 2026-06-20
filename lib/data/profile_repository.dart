import 'dart:convert';

import 'package:hive/hive.dart';

import '../domain/models/user_profile.dart';

class ProfileRepository {
  ProfileRepository(this._box);
  final Box<String> _box;

  static const String _key = 'profile';

  Future<UserProfile> loadOrCreateGuest() async {
    final raw = _box.get(_key);
    if (raw != null) {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }
    final guest = UserProfile.guest();
    await save(guest);
    return guest;
  }

  Future<void> save(UserProfile profile) =>
      _box.put(_key, jsonEncode(profile.toJson()));

  Future<void> clear() => _box.clear();
}
