import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/vocab/goal.dart';
import '../../l10n/app_localizations.dart';
import '../profile/personal_info_form.dart';
import '../settings/privacy_page.dart';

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
  PersonalInfoData? _personal; // null se l'utente salta il wizard

  Future<void> _finish() async {
    final repo = ref.read(profileRepositoryProvider);
    final current = await repo.loadOrCreateGuest();
    var profile = current.copyWith(
      onboardingCompleted: true,
      selectedGoals: _selected.toList(),
    );
    final p = _personal;
    if (p != null) {
      profile = profile.withPersonalData(
        firstName: p.firstName,
        lastName: p.lastName,
        birthDate: p.birthDate,
        pronoun: p.pronoun,
        occupation: p.occupation,
      );
    }
    await repo.save(profile);
    ref.invalidate(appStartProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: switch (_step) {
            // Consenso PRIMA di chiedere qualsiasi dato.
            0 => _Welcome(onNext: () => setState(() => _step = 1)),
            1 => _Consent(onAccept: () => setState(() => _step = 2)),
            2 => _PersonalInfo(
                onSkip: () => setState(() {
                  _personal = null;
                  _step = 3;
                }),
                onContinue: (data) => setState(() {
                  _personal = data;
                  _step = 3;
                }),
              ),
            _ => _Goals(
                selected: _selected,
                onToggle: (g) => setState(
                  () => _selected.contains(g) ? _selected.remove(g) : _selected.add(g),
                ),
                onNext: _finish, // ultimo step: completa l'onboarding
              ),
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

class _PersonalInfo extends StatefulWidget {
  const _PersonalInfo({required this.onSkip, required this.onContinue});
  final VoidCallback onSkip;
  final ValueChanged<PersonalInfoData> onContinue;

  @override
  State<_PersonalInfo> createState() => _PersonalInfoState();
}

class _PersonalInfoState extends State<_PersonalInfo> {
  PersonalInfoData _data = const PersonalInfoData();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(l10n.wizardTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(l10n.wizardNote, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            child: PersonalInfoForm(onChanged: (d) => _data = d),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            TextButton(onPressed: widget.onSkip, child: Text(l10n.skip)),
            const Spacer(),
            FilledButton(
              onPressed: () => widget.onContinue(_data),
              child: Text(l10n.continueLabel),
            ),
          ],
        ),
      ],
    );
  }
}

/// Step finale: consenso privacy. Ripete il disclaimer (i dati restano sul
/// dispositivo) e conclude l'onboarding con "Accetto".
class _Consent extends StatelessWidget {
  const _Consent({required this.onAccept});
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(l10n.onbConsentTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            child: Text(l10n.privInBriefB,
                style: Theme.of(context).textTheme.bodyMedium),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PrivacyPage()),
            ),
            child: Text(l10n.privTitle),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton(onPressed: onAccept, child: Text(l10n.onbAccept)),
        ),
      ],
    );
  }
}
