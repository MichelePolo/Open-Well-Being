import 'dart:convert';

import 'package:hive/hive.dart';

import '../domain/models/mood_entry.dart';

class MoodRepository {
  MoodRepository(this._box);
  final Box<String> _box;

  Future<void> add(MoodEntry entry) =>
      _box.put(entry.logId, jsonEncode(entry.toJson()));

  MoodEntry? getById(String id) {
    final raw = _box.get(id);
    if (raw == null) return null;
    return MoodEntry.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  List<MoodEntry> getInRange(DateTime start, DateTime end) {
    final list = _box.values
        .map((raw) => MoodEntry.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .where((e) =>
            !e.timestamp.isBefore(start) && !e.timestamp.isAfter(end))
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return list;
  }

  Future<void> clear() => _box.clear();
}
