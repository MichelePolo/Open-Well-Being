import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/models/user_profile.dart';
import '../../l10n/app_localizations.dart';
import 'personal_info_form.dart';

/// Pagina per visualizzare/modificare i dati personali (gli stessi del wizard).
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  late final Future<UserProfile> _future;
  PersonalInfoData? _data; // null finché l'utente non modifica nulla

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
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
    Navigator.of(context).pop();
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
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(l10n.wizardNote,
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 16),
              PersonalInfoForm(
                initial: profile,
                onChanged: (d) => _data = d,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => _save(profile),
                child: Text(l10n.save),
              ),
            ],
          );
        },
      ),
    );
  }
}
