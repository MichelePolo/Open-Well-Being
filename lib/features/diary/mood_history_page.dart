import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/section_badge.dart';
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
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final note = entry.journalNote?.trim();
    // Stessa scocca delle card esercizi (ArticleCard): bianca, rounded 20, ombra.
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badge data (come "categoria · durata" degli esercizi).
                Align(
                  alignment: Alignment.centerLeft,
                  child: SectionBadge(
                      _dateLabel(l10n, entry.timestamp), AppColors.terracotta),
                ),
                const SizedBox(height: 12),
                // Titolo: emoji + umore.
                Row(
                  children: [
                    Text(moodEmoji(entry.moodScore),
                        style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        moodLabel(l10n, entry.moodScore),
                        style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                if (note != null && note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodyMedium?.copyWith(color: muted, height: 1.35),
                  ),
                ],
                if (entry.triggers.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in entry.triggers)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3EFEA),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(triggerTagLabel(l10n, tag),
                              style: t.bodySmall),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
