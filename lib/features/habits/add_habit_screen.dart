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

class _AddHabitScreenState extends ConsumerState<AddHabitScreen> {
  final TextEditingController _title = TextEditingController();
  HabitCategory _category = HabitCategory.mentalHealth;
  bool _reminder = false;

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

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) return;
    final habit = Habit(
      habitId: const Uuid().v4(),
      title: _title.text.trim(),
      category: _category,
      frequency: HabitFrequency.daily,
      daysOfWeek: const {},
      createdAt: DateTime.now(),
      reminderEnabled: _reminder,
      reminderTime: _reminder ? '09:00' : null,
      history: const {},
      schemaVersion: kSchemaVersion,
    );
    await ref.read(habitRepositoryProvider).upsert(habit);
    if (_reminder) {
      await ref.read(notificationSchedulerProvider).scheduleHabitReminder(habit);
    }
    if (!mounted) return;
    ref.read(refreshTickProvider.notifier).state++;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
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
          SwitchListTile(
            title: const Text('Ricevi un promemoria'),
            value: _reminder,
            onChanged: (v) => setState(() => _reminder = v),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _title.text.trim().isEmpty ? null : _save,
            child: const Text('Salva'),
          ),
        ],
      ),
    );
  }
}
