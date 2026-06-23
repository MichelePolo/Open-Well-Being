import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class InfoPage extends StatelessWidget {
  const InfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.infoTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.appTitle,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(l10n.infoTagline),
          const SizedBox(height: 16),
          Text(l10n.infoPrivacyHeading,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(l10n.infoPrivacyBody),
          const SizedBox(height: 16),
          Text(l10n.infoImportantHeading,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(l10n.infoImportantBody),
        ],
      ),
    );
  }
}
