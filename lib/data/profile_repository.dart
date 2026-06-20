import 'dart:async';
import 'dart:convert';

import 'package:hive/hive.dart';

import '../domain/models/user_profile.dart';

class ProfileRepository {
  ProfileRepository(this._box);
  final Box<String> _box;

  // Cache in-memoria: aggiornata sincronamente da save(); evita disk I/O su read.
  UserProfile? _cache;

  static const String _key = 'profile';

  Future<UserProfile> loadOrCreateGuest() async {
    if (_cache != null) return _cache!;
    final raw = _box.get(_key);
    if (raw != null) {
      _cache = UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      return _cache!;
    }
    _cache = UserProfile.guest();
    unawaited(Zone.root.run(() => _flush(_cache!)));
    return _cache!;
  }

  Future<void> save(UserProfile profile) async {
    _cache = profile; // in-memoria immediato
    // Il flush su disco gira nella root zone per non bloccare FakeAsync
    // (box.put avvia I/O reale; se siamo in FakeAsync la root zone garantisce
    // che la catena _writeTask di Hive venga drenata dal vero event loop)
    unawaited(Zone.root.run(() => _flush(profile)));
  }

  Future<void> _flush(UserProfile profile) =>
      _box.put(_key, jsonEncode(profile.toJson()));
}
