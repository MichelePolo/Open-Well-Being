import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/gradient_button.dart';
import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/user_profile.dart';
import '../../l10n/app_localizations.dart';
import '../onboarding/onboarding_flow.dart' show goalLabel;
import '../settings/data_portability.dart';
import 'personal_info_form.dart';

const Color _green = Color(0xFF2E7D32);

/// Pagina per visualizzare/modificare i dati personali + pannello avanzato
/// (info progetto, aree di lavoro attive, reset dati locali).
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  late final Future<UserProfile> _future;
  PersonalInfoData? _data; // null finché l'utente non modifica nulla
  bool _advancedOpen = false;

  @override
  void initState() {
    super.initState();
    _future = ref.read(profileRepositoryProvider).loadOrCreateGuest();
  }

  Future<void> _save(UserProfile current) async {
    final d = _data;
    final updated = d == null
        ? current
        : current.withPersonalData(
            firstName: d.firstName,
            lastName: d.lastName,
            birthDate: d.birthDate,
            pronoun: d.pronoun,
            occupation: d.occupation,
          );
    await ref.read(profileRepositoryProvider).save(updated);
    ref.invalidate(currentProfileProvider); // aggiorna saluto Home + gate chat
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
    Navigator.of(context).pop();
  }

  Future<void> _confirmReset() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.profileResetAll),
        content: Text(l10n.profileResetBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
                foregroundColor: Theme.of(ctx).colorScheme.error),
            child: Text(l10n.settingsDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    // Cancella i box locali (umore/diario/abitudini/profilo). Il modello AI
    // scaricato vive in uno storage separato e NON viene toccato.
    await ref.read(dataPortabilityProvider).deleteAll();
    if (!mounted) return;
    ref.invalidate(appStartProvider); // onboardingCompleted=false → torna all'onboarding
    ref.read(refreshTickProvider.notifier).state++;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.settingsDeleted)));
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: FutureBuilder<UserProfile>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final profile = snap.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.wizardNote, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 16),
                PersonalInfoForm(initial: profile, onChanged: (d) => _data = d),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: GradientButton(label: l10n.save, onPressed: () => _save(profile)),
                ),
                const SizedBox(height: 16),
                const Divider(),
                _advancedHeader(l10n),
                if (_advancedOpen) _advancedContent(l10n, profile),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _advancedHeader(AppLocalizations l10n) {
    return InkWell(
      onTap: () => setState(() => _advancedOpen = !_advancedOpen),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: AppColors.terracotta, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.profileAdvancedTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
            Icon(_advancedOpen ? Icons.expand_less : Icons.expand_more,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  Widget _advancedContent(AppLocalizations l10n, UserProfile profile) {
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Row(
          children: [
            Flexible(
              child: Text(l10n.onbProjectTag,
                  style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2E3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(l10n.profileFreeBadge,
                  style: t.labelSmall
                      ?.copyWith(color: _green, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(l10n.profileProjectBody, style: t.bodyMedium?.copyWith(color: muted)),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F8F1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDDEBDD)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _bullet(l10n.profileBullet1),
              const SizedBox(height: 8),
              _bullet(l10n.profileBullet2),
              const SizedBox(height: 8),
              _bullet(l10n.profileBullet3),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.profileActiveAreas.toUpperCase(),
          style: t.labelSmall
              ?.copyWith(color: muted, fontWeight: FontWeight.w700, letterSpacing: 0.8),
        ),
        const SizedBox(height: 8),
        if (profile.selectedGoals.isEmpty)
          Text('—', style: t.bodyMedium?.copyWith(color: muted))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in profile.selectedGoals)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3EFEA),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(goalLabel(l10n, g), style: t.bodyMedium),
                ),
            ],
          ),
        const SizedBox(height: 14),
        const Divider(),
        Row(
          children: [
            Text(l10n.profileOfflineLocal,
                style: t.bodySmall?.copyWith(color: muted)),
            const Spacer(),
            TextButton.icon(
              onPressed: _confirmReset,
              icon: const Icon(Icons.logout, size: 18),
              label: Text(l10n.profileResetAll),
              style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error),
            ),
          ],
        ),
      ],
    );
  }

  Widget _bullet(String text) {
    return Text(
      '✓ $text',
      style: Theme.of(context)
          .textTheme
          .bodyMedium
          ?.copyWith(color: _green, fontWeight: FontWeight.w600),
    );
  }
}
