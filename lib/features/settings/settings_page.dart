import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/models/user_profile.dart';
import '../chat/gemma_model_controller.dart';
import '../chat/llm_engine.dart';
import 'data_portability.dart';
import 'info_page.dart';
import 'privacy_page.dart';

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

  Future<void> _selectAiProvider(String providerId) async {
    if (_profile == null) return;
    final updated = _profile!.copyWith(aiProviderId: providerId);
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
          // AI Provider section
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'Assistente AI',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          RadioGroup<String>(
            groupValue: profile?.aiProviderId ?? 'on_device',
            onChanged: profile == null ? (_) {} : (v) => _selectAiProvider(v!),
            child: const Column(
              children: [
                RadioListTile<String>(
                  title: Text('On-device (consigliato)'),
                  value: 'on_device',
                ),
                RadioListTile<String>(
                  title: Text('Usa la mia chiave (BYO)'),
                  value: 'byo_key',
                ),
              ],
            ),
          ),
          if (profile?.aiProviderId == 'byo_key')
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'I tuoi messaggi verranno inviati al provider cloud scelto — fuori dal tuo dispositivo.',
                  ),
                ),
              ),
            ),
          _ModelStatusSection(),
          const Divider(),
          // Info page
          ListTile(
            title: const Text('Info sul Progetto'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const InfoPage()),
            ),
          ),
          // Privacy
          ListTile(
            title: const Text('Privacy'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PrivacyPage()),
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

class _ModelStatusSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modelState = ref.watch(gemmaModelControllerProvider);
    final status = modelState.status;
    final progress = modelState.progress;

    final String statusLabel;
    switch (status) {
      case LlmModelStatus.absent:
      case LlmModelStatus.error:
        statusLabel = 'Modello non scaricato';
      case LlmModelStatus.downloading:
        final pct = (progress * 100).round();
        statusLabel = 'Download… $pct%';
      case LlmModelStatus.ready:
        statusLabel = 'Modello pronto';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(statusLabel, style: Theme.of(context).textTheme.bodySmall),
          if (status == LlmModelStatus.downloading)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: LinearProgressIndicator(value: progress),
            ),
          if (status == LlmModelStatus.absent || status == LlmModelStatus.error) ...[
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () =>
                  ref.read(gemmaModelControllerProvider.notifier).download(),
              child: const Text('Scarica modello AI'),
            ),
            Text(
              '~2,6 GB · meglio in Wi-Fi',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
