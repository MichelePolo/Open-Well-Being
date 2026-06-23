import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../domain/models/habit.dart';
import '../../domain/schema.dart';
import '../../domain/vocab/habit_enums.dart';

const Map<HabitCategory, String> habitCategoryLabels = {
  HabitCategory.mentalHealth: 'Salute mentale',
  HabitCategory.body: 'Corpo',
  HabitCategory.productivity: 'Produttività',
  HabitCategory.rest: 'Riposo',
};

class AddHabitScreen extends ConsumerStatefulWidget {
  const AddHabitScreen({super.key});

  @override
  ConsumerState<AddHabitScreen> createState() => _AddHabitScreenState();
}

const Map<int, String> _dayLabels = {
  1: 'Lun',
  2: 'Mar',
  3: 'Mer',
  4: 'Gio',
  5: 'Ven',
  6: 'Sab',
  7: 'Dom',
};

class _AddHabitScreenState extends ConsumerState<AddHabitScreen> {
  final TextEditingController _title = TextEditingController();
  HabitCategory _category = HabitCategory.mentalHealth;
  bool _reminder = false;
  bool _custom = false;
  final Set<int> _days = {};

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
    final granted =
        await ref.read(notificationSchedulerProvider).ensurePermission();
    if (!mounted) return;
    if (granted) {
      setState(() => _reminder = true);
    } else {
      setState(() => _reminder = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Per i promemoria serve il permesso notifiche. '
            'Abilitalo dalle Impostazioni.',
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
      reminderTime: _reminder ? '09:00' : null,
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
    // Scrollabile: con "Giorni scelti" il form cresce e, a tastiera aperta o su
    // schermi bassi, supererebbe l'altezza disponibile rendendo "Salva"
    // irraggiungibile (RenderFlex overflow). Lo scroll lo evita.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _title,
            decoration: const InputDecoration(
              labelText: 'Cosa vuoi far diventare un\'abitudine?',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              for (final entry in habitCategoryLabels.entries)
                ChoiceChip(
                  label: Text(entry.value),
                  selected: _category == entry.key,
                  onSelected: (_) => setState(() => _category = entry.key),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Tutti i giorni'),
                selected: !_custom,
                onSelected: (_) => setState(() {
                  _custom = false;
                  _days.clear();
                }),
              ),
              ChoiceChip(
                label: const Text('Giorni scelti'),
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
                for (final entry in _dayLabels.entries)
                  FilterChip(
                    label: Text(entry.value),
                    selected: _days.contains(entry.key),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _days.add(entry.key);
                      } else {
                        _days.remove(entry.key);
                      }
                    }),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Ricevi un promemoria'),
            value: _reminder,
            onChanged: _onReminderChanged,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _canSave ? _save : null,
            child: const Text('Salva'),
          ),
        ],
      ),
    );
  }
}
