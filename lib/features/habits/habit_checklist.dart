import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/util/dates.dart';
import '../../domain/models/habit.dart';
import '../../l10n/app_localizations.dart';

class HabitChecklist extends ConsumerStatefulWidget {
  const HabitChecklist({super.key, this.onAddHabit});
  final VoidCallback? onAddHabit;

  @override
  ConsumerState<HabitChecklist> createState() => _HabitChecklistState();
}

class _HabitChecklistState extends ConsumerState<HabitChecklist> {
  Future<void> _toggle(Habit habit, bool value) async {
    await ref.read(habitRepositoryProvider).setCompletion(habit.habitId, DateTime.now(), value);
    if (!mounted) return;
    ref.read(refreshTickProvider.notifier).state++;
    setState(() {});
  }

  /// Riga abitudine. Se [completed] il titolo è ingrigito e barrato.
  Widget _tile(Habit h, {required bool completed}) {
    final theme = Theme.of(context);
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        h.title,
        style: completed
            ? TextStyle(
                color: theme.disabledColor,
                decoration: TextDecoration.lineThrough,
              )
            : null,
      ),
      value: completed,
      onChanged: (v) => _toggle(h, v ?? false),
    );
  }

  /// Sezione accordion (ExpansionTile) per un gruppo di abitudini.
  /// [headerColor] tinge intestazione e icona (colore app per "Da fare",
  /// grigio per "Completate" così è subito distinguibile).
  Widget _section(String title, List<Habit> items,
      {required bool completed,
      required bool expanded,
      required Color headerColor}) {
    return Theme(
      // niente linee divisorie attorno all'ExpansionTile.
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        title: Text(
          AppLocalizations.of(context)!.habitsSectionCount(title, items.length),
          style: TextStyle(color: headerColor, fontWeight: FontWeight.w600),
        ),
        iconColor: headerColor,
        collapsedIconColor: headerColor,
        initiallyExpanded: expanded,
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        children: [for (final h in items) _tile(h, completed: completed)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(refreshTickProvider);
    final key = dateKey(DateTime.now());
    // Mostriamo TUTTE le abitudini, spuntabili ogni giorno. I "giorni scelti"
    // (daysOfWeek) influenzano solo i promemoria, non la visibilità in Home.
    final habits = ref.read(habitRepositoryProvider).getAll();
    final todo = habits.where((h) => h.history[key] != true).toList();
    final done = habits.where((h) => h.history[key] == true).toList();
    final progress = habits.isEmpty ? 0.0 : done.length / habits.length;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.habitsYourHabits, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: progress),
        const SizedBox(height: 8),
        // "Da fare" in evidenza (espansa, colore app); "Completate" raccolta e
        // ingrigita per distinguerla.
        if (todo.isNotEmpty)
          _section(l10n.habitsTodo, todo,
              completed: false,
              expanded: true,
              headerColor: theme.colorScheme.primary),
        if (done.isNotEmpty)
          _section(l10n.habitsDone, done,
              completed: true,
              expanded: false,
              headerColor: theme.disabledColor),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: widget.onAddHabit,
            icon: const Icon(Icons.add),
            label: Text(l10n.habitsAdd),
          ),
        ),
      ],
    );
  }
}
