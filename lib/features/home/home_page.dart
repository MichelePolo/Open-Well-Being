import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/util/dates.dart';
import '../../domain/models/mood_entry.dart';
import '../../l10n/app_localizations.dart';
import '../habits/add_habit_screen.dart';
import '../habits/habit_checklist.dart';
import '../learn/article_reader_page.dart';
import '../learn/learn_catalog.dart';
import '../mood/mood_check_in.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key, this.onTalkToEliza});
  final VoidCallback? onTalkToEliza;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    ref.watch(refreshTickProvider);
    final bounds = dayBounds(DateTime.now());
    final todays = ref.watch(moodRepositoryProvider).getInRange(bounds.start, bounds.end);
    final MoodEntry? latest = todays.isEmpty ? null : todays.last;

    final name = ref.watch(currentProfileProvider).valueOrNull?.firstName?.trim();
    final hasName = name != null && name.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hasName ? l10n.homeMoodQuestionNamed(name) : l10n.homeMoodQuestionAnon,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 16),
          if (latest == null)
            MoodCheckIn(onTalkToEliza: onTalkToEliza)
          else
            Text(
              l10n.homeMoodToday(
                moodLabel(l10n, latest.moodScore),
                '${latest.timestamp.hour.toString().padLeft(2, '0')}:'
                '${latest.timestamp.minute.toString().padLeft(2, '0')}',
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          const SizedBox(height: 24),
          HabitChecklist(
            onAddHabit: () async {
              await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => const Scaffold(body: SafeArea(child: AddHabitScreen())),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          Builder(builder: (context) {
            final suggestion = dailySuggestion(DateTime.now(),
                lang: Localizations.localeOf(context).languageCode);
            return Card(
              child: ListTile(
                title: Text(l10n.homeTipOfDay),
                subtitle: Text(l10n.tipMeta(suggestion.title, suggestion.minutes)),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ArticleReaderPage(article: suggestion)),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
