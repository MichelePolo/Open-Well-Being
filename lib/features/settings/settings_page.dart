import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/models/user_profile.dart';
import 'data_portability.dart';
import 'info_page.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  UserProfile? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile =
        await ref.read(profileRepositoryProvider).loadOrCreateGuest();
    if (!mounted) return;
    setState(() => _profile = profile);
  }

  Future<void> _toggleNotifications(bool value) async {
    if (_profile == null) return;
    final updated = _profile!.copyWith(notificationsEnabled: value);
    await ref.read(profileRepositoryProvider).save(updated);
    if (!mounted) return;
    setState(() => _profile = updated);
  }

  Future<void> _exportData() async {
    try {
      final json =
          await ref.read(dataPortabilityProvider).exportToJson();
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Dati esportati'),
          content: SingleChildScrollView(child: SelectableText(json)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Chiudi'),
            ),
          ],
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Errore durante l\'esportazione')),
      );
    }
  }

  Future<void> _confirmDeleteAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancella tutti i dati'),
        content: const Text(
          'Questa operazione elimina in modo permanente tutti i tuoi dati. '
          'Non è possibile annullare.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annulla'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Elimina'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(dataPortabilityProvider).deleteAll();
    if (!mounted) return;
    setState(() => _profile = null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tutti i dati sono stati eliminati')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    return Scaffold(
      appBar: AppBar(title: const Text('Impostazioni')),
      body: ListView(
        children: [
          // Profile summary
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              profile == null
                  ? 'Caricamento…'
                  : 'Modalità: ospite · Obiettivi: ${profile.selectedGoals.length}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const Divider(),
          // Notifications toggle
          SwitchListTile(
            title: const Text('Notifiche'),
            value: profile?.notificationsEnabled ?? true,
            onChanged: profile == null ? null : _toggleNotifications,
          ),
          const Divider(),
          // Info page
          ListTile(
            title: const Text('Info sul Progetto'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const InfoPage()),
            ),
          ),
          const Divider(),
          // Export
          ListTile(
            title: const Text('Esporta i miei dati'),
            trailing: const Icon(Icons.download_outlined),
            onTap: _profile == null ? null : _exportData,
          ),
          // Delete all
          ListTile(
            title: const Text(
              'Cancella tutti i dati',
              style: TextStyle(color: Colors.red),
            ),
            trailing: const Icon(Icons.delete_forever, color: Colors.red),
            onTap: _profile == null ? null : _confirmDeleteAll,
          ),
        ],
      ),
    );
  }
}
