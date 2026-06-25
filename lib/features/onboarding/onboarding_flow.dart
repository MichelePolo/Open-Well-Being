import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/vocab/goal.dart';
import '../../l10n/app_localizations.dart';

/// Etichetta localizzata di un obiettivo di benessere.
String goalLabel(AppLocalizations l10n, Goal g) => switch (g) {
      Goal.reduceAnxiety => l10n.onbGoalAnxiety,
      Goal.betterSleep => l10n.onbGoalSleep,
      Goal.productivity => l10n.onbGoalProductivity,
      Goal.selfEsteem => l10n.onbGoalSelfEsteem,
      Goal.stress => l10n.onbGoalStress,
      Goal.relationships => l10n.onbGoalRelationships,
    };

/// Onboarding a 3 fasi (vedi spec 2026-06-25): Benvenuto+nome → Obiettivi → Sync.
class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  int _step = 0;
  final TextEditingController _name = TextEditingController();
  final Set<Goal> _selected = {};

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final repo = ref.read(profileRepositoryProvider);
    final current = await repo.loadOrCreateGuest();
    var profile = current.copyWith(
      onboardingCompleted: true,
      selectedGoals: _selected.toList(),
    );
    final name = _name.text.trim();
    if (name.isNotEmpty) profile = profile.copyWith(firstName: name);
    await repo.save(profile);
    ref.invalidate(appStartProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: switch (_step) {
          0 => _OnboardingScaffold(
              step: 0,
              child: _Phase1Welcome(
                nameController: _name,
                onNext: () => setState(() => _step = 1),
              ),
            ),
          1 => _OnboardingScaffold(
              step: 1,
              child: _Phase2Goals(
                selected: _selected,
                onToggle: (g) => setState(() =>
                    _selected.contains(g) ? _selected.remove(g) : _selected.add(g)),
                onBack: () => setState(() => _step = 0),
                onNext: () => setState(() => _step = 2),
              ),
            ),
          _ => _OnboardingScaffold(
              step: 2,
              child: _Phase3Sync(
                onBack: () => setState(() => _step = 1),
                onProceed: _finish,
              ),
            ),
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────── componenti

/// Sfondo a gradiente tenue + card bianca arrotondata + header con barra a fasi.
class _OnboardingScaffold extends StatelessWidget {
  const _OnboardingScaffold({required this.step, required this.child});
  final int step;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF3EC), Color(0xFFFCEEF1)],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _StepHeader(step: step),
                const SizedBox(height: 20),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.step});
  final int step;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        for (int i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: i == step ? 28 : 10,
              height: 8,
              decoration: BoxDecoration(
                gradient: i == step ? AppColors.ctaGradient : null,
                color: i == step ? null : const Color(0xFFE7E1DB),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        const Spacer(),
        Text(
          l10n.onbPhase(step + 1),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

/// Pulsante primario a gradiente arancio→rosso.
class _GradientButton extends StatelessWidget {
  const _GradientButton({required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        gradient: AppColors.ctaGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.ctaEnd.withValues(alpha: 0.30),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 18),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pulsante secondario (es. "Indietro") in tinta neutra.
class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: const Color(0xFFF3EFEA),
        foregroundColor: AppColors.textDark,
        minimumSize: const Size(0, 54),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      child: Text(label),
    );
  }
}

/// Etichetta in maiuscoletto spaziato.
class _CapsLabel extends StatelessWidget {
  const _CapsLabel(this.text, {this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
    );
  }
}

// ───────────────────────────────────────────────────────────────── Fase 1

class _Phase1Welcome extends StatelessWidget {
  const _Phase1Welcome({required this.nameController, required this.onNext});
  final TextEditingController nameController;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.sunsetStart.withValues(alpha: 0.30),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.favorite, color: AppColors.terracotta),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.appTitle,
                      style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  _CapsLabel(l10n.onbProjectTag, color: AppColors.ctaStart),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(l10n.onbWelcomeTitle,
            style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Text(l10n.onbWelcomeBody,
            style: t.bodyMedium
                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF6FAF6),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2EDE2)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.verified_user_outlined, color: AppColors.sage, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CapsLabel(l10n.onbPrivacyCardTitle),
                    const SizedBox(height: 6),
                    Text(l10n.onbPrivacyCardBody,
                        style: t.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _CapsLabel(l10n.onbNameQuestion),
        const SizedBox(height: 8),
        TextField(
          controller: nameController,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
        ),
        const SizedBox(height: 20),
        _GradientButton(label: l10n.onbStartCta, onPressed: onNext),
      ],
    );
  }
}

// ───────────────────────────────────────────────────────────────── Fase 2

class _Phase2Goals extends StatelessWidget {
  const _Phase2Goals({
    required this.selected,
    required this.onToggle,
    required this.onBack,
    required this.onNext,
  });
  final Set<Goal> selected;
  final ValueChanged<Goal> onToggle;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.onbGoalsTitle,
            style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(l10n.onbGoalsSubtitle,
            style: t.bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 18),
        LayoutBuilder(builder: (context, c) {
          final w = (c.maxWidth - 12) / 2;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final g in Goal.values)
                SizedBox(
                  width: w,
                  child: _GoalTile(
                    label: goalLabel(l10n, g),
                    selected: selected.contains(g),
                    onTap: () => onToggle(g),
                  ),
                ),
            ],
          );
        }),
        const SizedBox(height: 22),
        Row(
          children: [
            _SecondaryButton(label: l10n.onbBack, onPressed: onBack),
            const SizedBox(width: 12),
            Expanded(child: _GradientButton(label: l10n.continueLabel, onPressed: onNext)),
          ],
        ),
      ],
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF6E6) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.ctaStart : const Color(0xFFE7E1DB),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? const Color(0xFFD9822B) : AppColors.textDark,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check, size: 18, color: AppColors.ctaStart),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────── Fase 3

class _Phase3Sync extends StatelessWidget {
  const _Phase3Sync({required this.onBack, required this.onProceed});
  final VoidCallback onBack;
  final VoidCallback onProceed;

  void _comingSoon(BuildContext context, AppLocalizations l10n) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.onbSyncSoon)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.onbSyncTitle,
            style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(l10n.onbSyncSubtitle,
            style: t.bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 18),
        _SyncOption(
          icon: Icons.language,
          label: l10n.onbSyncGoogle,
          onTap: () => _comingSoon(context, l10n),
        ),
        const SizedBox(height: 10),
        _SyncOption(
          icon: Icons.person_outline,
          label: l10n.onbSyncApple,
          onTap: () => _comingSoon(context, l10n),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F4F0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(l10n.onbSyncNote,
              style: t.bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            _SecondaryButton(label: l10n.onbBack, onPressed: onBack),
            const SizedBox(width: 12),
            Expanded(
              child: _GradientButton(
                label: l10n.onbProceedLocal,
                icon: Icons.auto_awesome,
                onPressed: onProceed,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SyncOption extends StatelessWidget {
  const _SyncOption({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 52),
        foregroundColor: AppColors.textDark,
        side: const BorderSide(color: Color(0xFFE7E1DB)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    );
  }
}
