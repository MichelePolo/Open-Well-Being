import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/vocab/goal.dart';
import '../../l10n/app_localizations.dart';

/// Etichetta localizzata di un obiettivo dell'onboarding.
String goalLabel(AppLocalizations l10n, Goal g) => switch (g) {
      Goal.reduceAnxiety => l10n.onbGoalAnxiety,
      Goal.stopProcrastination => l10n.onbGoalProcrastination,
      Goal.betterSleep => l10n.onbGoalSleep,
      Goal.productivity => l10n.onbGoalProductivity,
      Goal.mindfulness => l10n.onbGoalAwareness,
    };

class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  int _step = 0;
  final Set<Goal> _selected = {};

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
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(l10n.appTitle, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        Text(l10n.onbTagline),
        const Spacer(),
        FilledButton(onPressed: onNext, child: Text(l10n.onbStart)),
      ],
    );
  }
}

class _Goals extends StatelessWidget {
  const _Goals({
    required this.selected,
    required this.onToggle,
    required this.onNext,
  });
  final Set<Goal> selected;
  final ValueChanged<Goal> onToggle;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(l10n.onbWhatToWorkOn, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            for (final g in Goal.values)
              FilterChip(
                label: Text(goalLabel(l10n, g)),
                selected: selected.contains(g),
                onSelected: (_) => onToggle(g),
              ),
          ],
        ),
        const Spacer(),
        FilledButton(onPressed: onNext, child: Text(l10n.continueLabel)),
      ],
    );
  }
}

class _Account extends StatelessWidget {
  const _Account({required this.onGuest});
  final VoidCallback onGuest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(l10n.onbSyncTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Text(l10n.onbSyncBody),
        const Spacer(),
        FilledButton(onPressed: onGuest, child: Text(l10n.onbContinueGuest)),
      ],
    );
  }
}
