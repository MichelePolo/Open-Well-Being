import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/models/mood_entry.dart';
import '../../domain/vocab/trigger_tag.dart';
import '../../l10n/app_localizations.dart';
import '../habits/add_habit_screen.dart' show dayLabel;
import '../mood/add_details_screen.dart';
import '../mood/mood_check_in.dart' show moodEmoji, moodLabel;

/// Diario: cronologia delle voci d'umore (più recenti in alto), ognuna
/// toccabile per leggere/modificare trigger e diario.
class MoodHistoryPage extends ConsumerWidget {
  const MoodHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    ref.watch(refreshTickProvider); // rigenera dopo una modifica
    final entries = [
      ...ref.read(moodRepositoryProvider).getInRange(DateTime(2000), DateTime(2100)),
    ]..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    if (entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            l10n.diaryEmpty,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      itemBuilder: (context, i) => _DiaryCard(
        entry: entries[i],
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text(l10n.moodDetails)),
            body: AddDetailsScreen(
              moodScore: entries[i].moodScore,
              existingLogId: entries[i].logId,
            ),
          ),
        )),
      ),
    );
  }
}

class _DiaryCard extends StatelessWidget {
  const _DiaryCard({required this.entry, required this.onTap});
  final MoodEntry entry;
  final VoidCallback onTap;

  String _dateLabel(AppLocalizations l10n, DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dayLabel(l10n, d.weekday)} ${two(d.day)}/${two(d.month)}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final note = entry.journalNote?.trim();
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(moodEmoji(entry.moodScore),
                      style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _dateLabel(l10n, entry.timestamp),
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                        Text(moodLabel(l10n, entry.moodScore),
                            style: Theme.of(context).textTheme.titleMedium),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              if (entry.triggers.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final t in entry.triggers)
                      Chip(
                        label: Text(triggerTagLabel(l10n, t)),
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                  ],
                ),
              ],
              if (note != null && note.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  note,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
