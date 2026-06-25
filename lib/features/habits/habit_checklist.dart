import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/util/dates.dart';
import '../../domain/models/habit.dart';
import '../../l10n/app_localizations.dart';

const Color _green = AppColors.sage; // base verde "completato"
const Color _greenText = Color(0xFF4F7A53);
const Color _cardBorder = Color(0xFFE7E1DB);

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
    // TUTTE le abitudini, in ordine, spuntabili ogni giorno (i "giorni scelti"
    // valgono solo per i promemoria, non per la visibilità).
    final habits = ref.read(habitRepositoryProvider).getAll();
    final t = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _RoutineBadge(l10n.habitRoutine),
                  const SizedBox(height: 6),
                  // Stesso stile dell'intestazione del check-in (headlineSmall corsivo).
                  Text(l10n.habitsToday,
                      style: t.headlineSmall?.copyWith(fontStyle: FontStyle.italic)),
                ],
              ),
            ),
            _AddButton(tooltip: l10n.habitsAdd, onTap: widget.onAddHabit),
          ],
        ),
        const SizedBox(height: 14),
        for (final h in habits) ...[
          _HabitCard(
            habit: h,
            completed: h.history[key] == true,
            onToggle: (v) => _toggle(h, v),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _RoutineBadge extends StatelessWidget {
  const _RoutineBadge(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _green.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: _greenText,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.tooltip, required this.onTap});
  final String tooltip;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        color: Color(0xFFF3EFEA),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: const Icon(Icons.add),
        color: AppColors.textDark,
        tooltip: tooltip,
        onPressed: onTap,
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.completed,
    required this.onToggle,
  });
  final Habit habit;
  final bool completed;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final hasReminder = habit.reminderEnabled && habit.reminderTime != null;
    final l10n = AppLocalizations.of(context)!;

    return InkWell(
      onTap: () => onToggle(!completed),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: completed ? const Color(0xFFEFF5EA) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: completed ? _green.withValues(alpha: 0.55) : _cardBorder,
          ),
        ),
        child: Row(
          children: [
            _CheckBox(completed: completed),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.title,
                    style: t.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: completed ? muted : AppColors.textDark,
                      decoration:
                          completed ? TextDecoration.lineThrough : null,
                      decorationColor: muted,
                    ),
                  ),
                  if (hasReminder) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.schedule, size: 14, color: muted),
                        const SizedBox(width: 4),
                        Text(
                          l10n.habitReminderShort(habit.reminderTime!),
                          style: t.bodySmall?.copyWith(color: muted),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckBox extends StatelessWidget {
  const _CheckBox({required this.completed});
  final bool completed;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: completed ? _green : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: completed ? _green : const Color(0xFFCFC8C0),
          width: 2,
        ),
      ),
      child: completed
          ? const Icon(Icons.check, color: Colors.white, size: 22)
          : null,
    );
  }
}
