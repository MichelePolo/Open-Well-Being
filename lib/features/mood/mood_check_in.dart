import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/models/mood_entry.dart';
import '../../domain/vocab/mood_score.dart';
import '../../l10n/app_localizations.dart';
import 'add_details_screen.dart';

/// Etichetta localizzata di uno stato d'umore.
String moodLabel(AppLocalizations l10n, MoodScore score) => switch (score) {
      MoodScore.bad => l10n.moodVeryBad,
      MoodScore.no => l10n.moodBad,
      MoodScore.neutral => l10n.moodNeutral,
      MoodScore.good => l10n.moodGood,
      MoodScore.amazing => l10n.moodGreat,
    };

const Map<MoodScore, IconData> _moodIcons = {
  MoodScore.bad: Icons.sentiment_very_dissatisfied,
  MoodScore.no: Icons.sentiment_dissatisfied,
  MoodScore.neutral: Icons.sentiment_neutral,
  MoodScore.good: Icons.sentiment_satisfied,
  MoodScore.amazing: Icons.sentiment_very_satisfied,
};

class MoodCheckIn extends ConsumerStatefulWidget {
  const MoodCheckIn({super.key, this.onTalkToLivie});
  final VoidCallback? onTalkToLivie;

  @override
  ConsumerState<MoodCheckIn> createState() => _MoodCheckInState();
}

class _MoodCheckInState extends ConsumerState<MoodCheckIn> {
  MoodEntry? _saved;

  Future<void> _select(MoodScore score) async {
    final entry = MoodEntry.create(moodScore: score);
    await ref.read(moodRepositoryProvider).add(entry);
    if (!mounted) return;
    setState(() => _saved = entry);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.moodHowAreYou, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final score in MoodScore.values)
              Semantics(
                label: moodLabel(l10n, score),
                child: IconButton(
                  icon: Icon(_moodIcons[score]),
                  iconSize: 36,
                  tooltip: moodLabel(l10n, score),
                  onPressed: _saved == null ? () => _select(score) : null,
                ),
              ),
          ],
        ),
        if (_saved != null) ...[
          const SizedBox(height: 12),
          Text(l10n.moodRecorded(moodLabel(l10n, _saved!.moodScore))),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.edit_note),
            label: Text(l10n.moodAddDetails),
            onPressed: () async {
              await Navigator.of(context).push<bool>(MaterialPageRoute(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: Text(l10n.moodDetails)),
                  body: AddDetailsScreen(
                    moodScore: _saved!.moodScore,
                    existingLogId: _saved!.logId,
                  ),
                ),
              ));
              ref.read(refreshTickProvider.notifier).state++;
            },
          ),
          if (_saved!.moodScore == MoodScore.bad || _saved!.moodScore == MoodScore.no) ...[
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                title: Text(l10n.moodTalkToLivie),
                onTap: widget.onTalkToLivie,
              ),
            ),
          ],
        ],
      ],
    );
  }
}
