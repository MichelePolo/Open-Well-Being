import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/widgets/gradient_button.dart';
import '../../app/providers.dart';
import '../../domain/models/habit.dart';
import '../../domain/schema.dart';
import '../../domain/vocab/habit_enums.dart';
import '../../l10n/app_localizations.dart';

/// Etichetta localizzata di una categoria di abitudine.
String habitCategoryLabel(AppLocalizations l10n, HabitCategory c) => switch (c) {
      HabitCategory.mentalHealth => l10n.habitCategoryMentalHealth,
      HabitCategory.body => l10n.habitCategoryBody,
      HabitCategory.productivity => l10n.habitCategoryProductivity,
      HabitCategory.rest => l10n.habitCategoryRest,
    };

/// Etichetta breve localizzata di un giorno (1=lun … 7=dom).
String dayLabel(AppLocalizations l10n, int weekday) => switch (weekday) {
      1 => l10n.dayMon,
      2 => l10n.dayTue,
      3 => l10n.dayWed,
      4 => l10n.dayThu,
      5 => l10n.dayFri,
      6 => l10n.daySat,
      _ => l10n.daySun,
    };

class AddHabitScreen extends ConsumerStatefulWidget {
  const AddHabitScreen({super.key});

  @override
  ConsumerState<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends ConsumerState<AddHabitScreen> {
  final TextEditingController _title = TextEditingController();
  HabitCategory _category = HabitCategory.mentalHealth;
  bool _reminder = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  bool _custom = false;
  final Set<int> _days = {};

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime() async {
    final picked =
        await showTimePicker(context: context, initialTime: _reminderTime);
    if (picked != null && mounted) setState(() => _reminderTime = picked);
  }

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  bool get _canSave {
    if (_title.text.trim().isEmpty) return false;
    if (_custom && _days.isEmpty) return false;
    return true;
  }

  /// Richiede il permesso notifiche "just-in-time" quando l'utente attiva il
  /// promemoria. Se negato, lo switch torna OFF e un avviso rimanda alle
  /// Impostazioni (dopo un diniego Android non rimostra il dialog di sistema).
  Future<void> _onReminderChanged(bool value) async {
    if (!value) {
      setState(() => _reminder = false);
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final granted =
        await ref.read(notificationSchedulerProvider).ensurePermission();
    if (!mounted) return;
    if (granted) {
      setState(() => _reminder = true);
    } else {
      setState(() => _reminder = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.habitPermissionNeeded),
          action: SnackBarAction(
            label: l10n.openSettings,
            onPressed: () => ref
                .read(notificationSchedulerProvider)
                .openNotificationSettings(),
          ),
        ),
      );
    }
  }

  Future<void> _save() async {
    if (!_canSave) return;
    final habit = Habit(
      habitId: const Uuid().v4(),
      title: _title.text.trim(),
      category: _category,
      frequency: _custom ? HabitFrequency.custom : HabitFrequency.daily,
      daysOfWeek: _custom ? Set.of(_days) : const {},
      createdAt: DateTime.now(),
      reminderEnabled: _reminder,
      reminderTime: _reminder ? _fmt(_reminderTime) : null,
      history: const {},
      schemaVersion: kSchemaVersion,
    );
    await ref.read(habitRepositoryProvider).upsert(habit);
    if (_reminder) {
      // Best-effort: una schedulazione di notifica fallita (es. limiti di
      // piattaforma) NON deve impedire il salvataggio né il ritorno alla Home.
      try {
        await ref.read(notificationSchedulerProvider).scheduleHabitReminder(habit);
      } catch (_) {
        // ignorato: l'abitudine è già salvata; il promemoria si può riprovare.
      }
    }
    if (!mounted) return;
    ref.read(refreshTickProvider.notifier).state++;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Scrollabile: con "Giorni scelti" + tastiera il form supererebbe l'altezza
    // disponibile (RenderFlex overflow) rendendo "Salva" irraggiungibile.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _title,
            decoration: InputDecoration(
              labelText: l10n.habitWhatToMake,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              for (final c in HabitCategory.values)
                ChoiceChip(
                  label: Text(habitCategoryLabel(l10n, c)),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.habitEveryDay),
                selected: !_custom,
                onSelected: (_) => setState(() {
                  _custom = false;
                  _days.clear();
                }),
              ),
              ChoiceChip(
                label: Text(l10n.habitChosenDays),
                selected: _custom,
                onSelected: (_) => setState(() => _custom = true),
              ),
            ],
          ),
          if (_custom) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (var w = 1; w <= 7; w++)
                  FilterChip(
                    label: Text(dayLabel(l10n, w)),
                    selected: _days.contains(w),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _days.add(w);
                      } else {
                        _days.remove(w);
                      }
                    }),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          SwitchListTile(
            title: Text(l10n.habitReceiveReminder),
            value: _reminder,
            onChanged: _onReminderChanged,
          ),
          if (_reminder)
            ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(l10n.habitReminderAt(_fmt(_reminderTime))),
              trailing: const Icon(Icons.edit_outlined),
              onTap: _pickTime,
            ),
          const SizedBox(height: 16),
          GradientButton(
            label: l10n.save,
            onPressed: _canSave ? _save : null,
          ),
        ],
      ),
    );
  }
}
