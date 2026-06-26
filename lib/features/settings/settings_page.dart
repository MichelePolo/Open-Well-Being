import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/models/user_profile.dart';
import '../../l10n/app_localizations.dart';
import '../chat/gemma_model_controller.dart';
import '../chat/llm_engine.dart';
import '../profile/profile_page.dart';
import 'data_portability.dart';
import 'info_page.dart';
import 'privacy_page.dart';
import 'why_eliza_page.dart';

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
    final l10n = AppLocalizations.of(context)!;
    try {
      final json =
          await ref.read(dataPortabilityProvider).exportToJson();
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.settingsExported),
          content: SingleChildScrollView(child: SelectableText(json)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.close),
            ),
          ],
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsExportError)),
      );
    }
  }

  Future<void> _confirmDeleteAll() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsDeleteAll),
        content: Text(l10n.settingsDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: Text(l10n.settingsDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(dataPortabilityProvider).deleteAll();
    if (!mounted) return;
    setState(() => _profile = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.settingsDeleted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profile = _profile;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          // Profile summary
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              profile == null
                  ? l10n.settingsLoading
                  : l10n.settingsGuestMode(profile.selectedGoals.length),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const Divider(),
          // Dati personali (wizard) — modificabili
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(l10n.navProfile),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            ),
          ),
          const Divider(),
          // Notifications toggle
          SwitchListTile(
            title: Text(l10n.settingsNotifications),
            value: profile?.notificationsEnabled ?? true,
            onChanged: profile == null ? null : _toggleNotifications,
          ),
          const Divider(),
          // AI Provider section
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              l10n.settingsAiAssistant,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          RadioGroup<String>(
            groupValue: profile?.aiProviderId ?? 'on_device',
            onChanged: profile == null ? (_) {} : (v) => _selectAiProvider(v!),
            child: Column(
              children: [
                RadioListTile<String>(
                  title: Text(l10n.settingsAiOnDevice),
                  value: 'on_device',
                ),
                RadioListTile<String>(
                  title: Text(l10n.settingsAiByoKey),
                  value: 'byo_key',
                ),
              ],
            ),
          ),
          if (profile?.aiProviderId == 'byo_key')
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(l10n.settingsByoWarning),
                ),
              ),
            ),
          _ModelStatusSection(),
          const Divider(),
          // Perché Eliza (pagina educativa)
          ListTile(
            leading: const Icon(Icons.auto_awesome_outlined),
            title: Text(l10n.settingsWhyEliza),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const WhyElizaPage()),
            ),
          ),
          // Info page
          ListTile(
            title: Text(l10n.settingsInfoProject),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const InfoPage()),
            ),
          ),
          // Privacy
          ListTile(
            title: Text(l10n.privacy),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PrivacyPage()),
            ),
          ),
          const Divider(),
          // Export
          ListTile(
            title: Text(l10n.settingsExport),
            trailing: const Icon(Icons.download_outlined),
            onTap: _profile == null ? null : _exportData,
          ),
          // Delete all
          ListTile(
            title: Text(
              l10n.settingsDeleteAll,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            trailing: Icon(Icons.delete_forever,
                color: Theme.of(context).colorScheme.error),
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
    final l10n = AppLocalizations.of(context)!;
    final modelState = ref.watch(gemmaModelControllerProvider);
    final status = modelState.status;
    final progress = modelState.progress;

    final String statusLabel;
    switch (status) {
      case LlmModelStatus.absent:
      case LlmModelStatus.error:
        statusLabel = l10n.settingsModelAbsent;
      case LlmModelStatus.downloading:
        statusLabel = l10n.settingsModelDownloading((progress * 100).round());
      case LlmModelStatus.ready:
        statusLabel = l10n.settingsModelReady;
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
              child: Text(l10n.settingsDownloadModel),
            ),
            Text(
              l10n.settingsDownloadSize,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
