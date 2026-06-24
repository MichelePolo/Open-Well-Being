import 'package:uuid/uuid.dart';

import '../schema.dart';
import '../vocab/mood_score.dart';
import '../vocab/trigger_tag.dart';

class MoodEntry {
  const MoodEntry({
    required this.logId,
    required this.timestamp,
    required this.moodScore,
    required this.triggers,
    this.journalNote,
    this.sentimentAnalyzed,
    this.schemaVersion = kSchemaVersion,
  });

  final String logId;
  final DateTime timestamp;
  final MoodScore moodScore;
  final List<TriggerTag> triggers;
  final String? journalNote;
  final String? sentimentAnalyzed; // calcolato localmente (mai via LLM esterno)
  final int schemaVersion;

  factory MoodEntry.create({
    required MoodScore moodScore,
    List<TriggerTag> triggers = const [],
    String? journalNote,
  }) {
    return MoodEntry(
      logId: const Uuid().v4(),
      timestamp: DateTime.now(),
      moodScore: moodScore,
      triggers: triggers,
      journalNote: journalNote,
    );
  }

  Map<String, dynamic> toJson() => {
        'logId': logId,
        'timestamp': timestamp.toIso8601String(),
        'moodScore': moodScore.value,
        'triggers': triggers.map((t) => t.name).toList(),
        'journalNote': journalNote,
        'sentimentAnalyzed': sentimentAnalyzed,
        'schemaVersion': schemaVersion,
      };

  MoodEntry copyWith({
    MoodScore? moodScore,
    List<TriggerTag>? triggers,
    String? journalNote,
    String? sentimentAnalyzed,
  }) {
    return MoodEntry(
      logId: logId,
      timestamp: timestamp,
      moodScore: moodScore ?? this.moodScore,
      triggers: triggers ?? this.triggers,
      journalNote: journalNote ?? this.journalNote,
      sentimentAnalyzed: sentimentAnalyzed ?? this.sentimentAnalyzed,
      schemaVersion: schemaVersion,
    );
  }

  factory MoodEntry.fromJson(Map<String, dynamic> j) => MoodEntry(
        logId: j['logId'] as String,
        timestamp: DateTime.parse(j['timestamp'] as String),
        moodScore: MoodScore.fromValue(j['moodScore'] as int),
        triggers: (j['triggers'] as List)
            .map((e) => triggerTagFromName(e as String))
            .whereType<TriggerTag>()
            .toList(),
        journalNote: j['journalNote'] as String?,
        sentimentAnalyzed: j['sentimentAnalyzed'] as String?,
        schemaVersion: j['schemaVersion'] as int? ?? 1,
      );
}
