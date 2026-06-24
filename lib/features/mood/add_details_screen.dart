import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/models/mood_entry.dart';
import '../../domain/vocab/mood_score.dart';
import '../../domain/vocab/trigger_tag.dart';
import '../../l10n/app_localizations.dart';

class AddDetailsScreen extends ConsumerStatefulWidget {
  const AddDetailsScreen({super.key, required this.moodScore, this.existingLogId});
  final MoodScore moodScore;
  final String? existingLogId;

  @override
  ConsumerState<AddDetailsScreen> createState() => _AddDetailsScreenState();
}

class _AddDetailsScreenState extends ConsumerState<AddDetailsScreen> {
  final Set<TriggerTag> _triggers = {};
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final repo = ref.read(moodRepositoryProvider);
    final note = _note.text.isEmpty ? null : _note.text;
    final existingId = widget.existingLogId;
    if (existingId != null) {
      final existing = repo.getById(existingId);
      if (existing != null) {
        await repo.add(existing.copyWith(triggers: _triggers.toList(), journalNote: note));
      } else {
        await repo.add(MoodEntry.create(
            moodScore: widget.moodScore, triggers: _triggers.toList(), journalNote: note));
      }
    } else {
      await repo.add(MoodEntry.create(
          moodScore: widget.moodScore, triggers: _triggers.toList(), journalNote: note));
    }
    ref.read(refreshTickProvider.notifier).state++;
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.detailsWhatInfluenced, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final tag in TriggerTag.values)
                FilterChip(
                  label: Text(triggerTagLabel(l10n, tag)),
                  selected: _triggers.contains(tag),
                  onSelected: (_) => setState(() => _triggers.contains(tag)
                      ? _triggers.remove(tag)
                      : _triggers.add(tag)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: l10n.detailsJournalOptional,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: Text(l10n.save)),
        ],
      ),
    );
  }
}
