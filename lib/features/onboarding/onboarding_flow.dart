import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/vocab/goal.dart';

class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  int _step = 0;
  final Set<Goal> _selected = {};

  static const Map<Goal, String> _goalLabels = {
    Goal.reduceAnxiety: 'Ansia',
    Goal.stopProcrastination: 'Procrastinazione',
    Goal.betterSleep: 'Sonno',
    Goal.productivity: 'Produttività',
    Goal.mindfulness: 'Consapevolezza',
  };

  Future<void> _finish() async {
    final repo = ref.read(profileRepositoryProvider);
    final current = await repo.loadOrCreateGuest();
    await repo.save(current.copyWith(
      onboardingCompleted: true,
      selectedGoals: _selected.toList(),
    ));
    ref.invalidate(appStartProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: switch (_step) {
            0 => _Welcome(onNext: () => setState(() => _step = 1)),
            1 => _Goals(
                labels: _goalLabels,
                selected: _selected,
                onToggle: (g) => setState(
                  () => _selected.contains(g) ? _selected.remove(g) : _selected.add(g),
                ),
                onNext: () => setState(() => _step = 2),
              ),
            _ => _Account(onGuest: _finish),
          },
        ),
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.onNext});
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Open Well-Being', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        const Text("Un'app per te, gratis al 100% e privata."),
        const Spacer(),
        FilledButton(onPressed: onNext, child: const Text('Inizia')),
      ],
    );
  }
}

class _Goals extends StatelessWidget {
  const _Goals({
    required this.labels,
    required this.selected,
    required this.onToggle,
    required this.onNext,
  });
  final Map<Goal, String> labels;
  final Set<Goal> selected;
  final ValueChanged<Goal> onToggle;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text('Su cosa vuoi lavorare?', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            for (final entry in labels.entries)
              FilterChip(
                label: Text(entry.value),
                selected: selected.contains(entry.key),
                onSelected: (_) => onToggle(entry.key),
              ),
          ],
        ),
        const Spacer(),
        FilledButton(onPressed: onNext, child: const Text('Continua')),
      ],
    );
  }
}

class _Account extends StatelessWidget {
  const _Account({required this.onGuest});
  final VoidCallback onGuest;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Vuoi sincronizzare?', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        const Text('Puoi creare un account più tardi. I tuoi dati restano sul telefono.'),
        const Spacer(),
        FilledButton(onPressed: onGuest, child: const Text('Continua come ospite')),
      ],
    );
  }
}
