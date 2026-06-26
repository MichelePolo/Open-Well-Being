import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/widgets/gradient_button.dart';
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
  void initState() {
    super.initState();
    // Precarica trigger e diario dall'entry esistente (modifica, non solo aggiunta).
    final id = widget.existingLogId;
    if (id != null) {
      final existing = ref.read(moodRepositoryProvider).getById(id);
      if (existing != null) {
        _triggers.addAll(existing.triggers);
        _note.text = existing.journalNote ?? '';
      }
    }
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final repo = ref.read(moodRepositoryProvider);
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    final existingId = widget.existingLogId;
    final existing = existingId == null ? null : repo.getById(existingId);
    if (existing != null) {
      await repo.add(existing.copyWith(triggers: _triggers.toList(), journalNote: note));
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel(l10n.detailsTriggersTitle),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in TriggerTag.values)
                FilterChip(
                  label: Text(triggerTagLabel(l10n, tag)),
                  selected: _triggers.contains(tag),
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _triggers.contains(tag)
                      ? _triggers.remove(tag)
                      : _triggers.add(tag)),
                ),
            ],
          ),
          const SizedBox(height: 24),
          _SectionLabel(l10n.detailsJournalTitle),
          const SizedBox(height: 10),
          TextField(
            controller: _note,
            minLines: 5,
            maxLines: 10,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l10n.detailsJournalHint,
              border: const OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: GradientButton(label: l10n.save, onPressed: _save),
          ),
        ],
      ),
    );
  }
}

/// Intestazione di sezione in maiuscoletto spaziato, come nel mockup.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
    );
  }
}
