import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Informativa privacy in-app. Rispecchia `docs/legal/privacy-policy.md`
/// (sintesi delle sezioni chiave), localizzata IT/EN.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacy)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.privTitle,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(l10n.privUpdated, style: const TextStyle(fontStyle: FontStyle.italic)),
          const SizedBox(height: 16),
          _H(l10n.privInBriefH),
          Text(l10n.privInBriefB),
          _H(l10n.privDataH),
          Text(l10n.privDataB),
          _H(l10n.privNetH),
          Text(l10n.privNetB),
          _H(l10n.privNoSaleH),
          Text(l10n.privNoSaleB),
          _H(l10n.privControlsH),
          Text(l10n.privControlsB),
          _H(l10n.privSecurityH),
          Text(l10n.privSecurityB),
          _H(l10n.privMinorsH),
          Text(l10n.privMinorsB),
          const SizedBox(height: 16),
          Text(l10n.privFootnote, style: const TextStyle(fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }
}

class _H extends StatelessWidget {
  const _H(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 4),
        child: Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      );
}
