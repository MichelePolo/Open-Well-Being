import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/util/dates.dart';
import '../../domain/models/mood_entry.dart';
import '../../l10n/app_localizations.dart';
import '../habits/add_habit_screen.dart';
import '../habits/habit_checklist.dart';
import '../learn/article_reader_page.dart';
import '../learn/learn_article.dart';
import '../learn/learn_catalog.dart';
import '../mood/mood_check_in.dart';

const Color _cbtBlue = Color(0xFF5C7CB8);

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
          _SectionBadge(l10n.homeDiaryBadge, AppColors.terracotta),
          const SizedBox(height: 8),
          Text(
            hasName ? l10n.homeMoodQuestionNamed(name) : l10n.homeMoodQuestionAnon,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 16),
          // Sempre visibile e modificabile: pre-caricato con l'umore di oggi (se c'è).
          MoodCheckIn(initial: latest, onTalkToEliza: onTalkToEliza),
          const Divider(height: 40),
          HabitChecklist(
            onAddHabit: () async {
              await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => const Scaffold(body: SafeArea(child: AddHabitScreen())),
                ),
              );
            },
          ),
          const Divider(height: 40),
          const _SectionBadge('CBT', _cbtBlue),
          const SizedBox(height: 8),
          Text(
            l10n.homeTipOfDay,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 12),
          Builder(builder: (context) {
            final suggestion = dailySuggestion(DateTime.now(),
                lang: Localizations.localeOf(context).languageCode);
            return Card(
              child: ListTile(
                title: Text(suggestion.title),
                subtitle: Text(l10n.contentMeta(
                    learnCategoryLabel(l10n, suggestion.category), suggestion.minutes)),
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

/// Etichetta-sezione in maiuscoletto spaziato dentro una pill tenue,
/// declinata nel colore della sezione (es. WELLNESS DIARY, CBT).
class _SectionBadge extends StatelessWidget {
  const _SectionBadge(this.text, this.color);
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
      ),
    );
  }
}
