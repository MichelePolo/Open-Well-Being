import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/util/dates.dart';
import '../../domain/models/habit.dart';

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

  @override
  Widget build(BuildContext context) {
    ref.watch(refreshTickProvider);
    final key = dateKey(DateTime.now());
    // Mostriamo TUTTE le abitudini, spuntabili ogni giorno. I "giorni scelti"
    // (daysOfWeek) influenzano solo i promemoria, non la visibilità in Home.
    final habits = ref.read(habitRepositoryProvider).getAll();
    final done = habits.where((h) => h.history[key] == true).length;
    final progress = habits.isEmpty ? 0.0 : done / habits.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Le tue abitudini', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: progress),
        const SizedBox(height: 8),
        for (final h in habits)
          CheckboxListTile(
            title: Text(h.title),
            value: h.history[key] == true,
            onChanged: (v) => _toggle(h, v ?? false),
          ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: widget.onAddHabit,
            icon: const Icon(Icons.add),
            label: const Text('Aggiungi abitudine'),
          ),
        ),
      ],
    );
  }
}
