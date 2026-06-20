import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/util/dates.dart';
import '../../domain/models/mood_entry.dart';
import '../habits/add_habit_screen.dart';
import '../habits/habit_checklist.dart';
import '../learn/article_reader_page.dart';
import '../learn/learn_catalog.dart';
import '../mood/mood_check_in.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key, this.onTalkToLivie});
  final VoidCallback? onTalkToLivie;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(refreshTickProvider);
    final bounds = dayBounds(DateTime.now());
    final todays = ref.watch(moodRepositoryProvider).getInRange(bounds.start, bounds.end);
    final MoodEntry? latest = todays.isEmpty ? null : todays.last;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ciao 👋', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          if (latest == null)
            MoodCheckIn(onTalkToLivie: onTalkToLivie)
          else
            Text(
              'Umore di oggi: ${moodLabels[latest.moodScore]} '
              '(${latest.timestamp.hour.toString().padLeft(2, '0')}:'
              '${latest.timestamp.minute.toString().padLeft(2, '0')})',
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
            final suggestion = dailySuggestion(DateTime.now());
            return Card(
              child: ListTile(
                title: const Text('Suggerimento del giorno'),
                subtitle: Text('${suggestion.title} · ${suggestion.minutes} min'),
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
