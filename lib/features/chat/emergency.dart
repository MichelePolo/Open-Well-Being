import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

class EmergencyResource {
  const EmergencyResource({
    required this.name,
    required this.phone,
    required this.description,
  });
  final String name;
  final String phone;
  final String description;
}

/// ⚠️ Risorse di emergenza (Italia) localizzate — numeri da VERIFICARE
/// ufficialmente prima del rilascio (vedi docs/clinical/crisis-safety-review.md).
/// I nomi propri restano invariati; descrizioni e nome generico localizzati.
List<EmergencyResource> emergencyResourcesFor(AppLocalizations l10n) => [
      EmergencyResource(
        name: l10n.emName112,
        phone: '112',
        description: l10n.emDesc112,
      ),
      EmergencyResource(
        name: 'Telefono Amico Italia',
        phone: '02 2327 2327',
        description: l10n.emDescTelefonoAmico,
      ),
      EmergencyResource(
        name: 'Samaritans Onlus',
        phone: '06 77208977',
        description: l10n.emDescSamaritans,
      ),
      EmergencyResource(
        name: 'Telefono Azzurro',
        phone: '19696',
        description: l10n.emDescAzzurro,
      ),
    ];

class EmergencySupport extends StatelessWidget {
  const EmergencySupport({
    super.key,
    this.resources,
    this.onCall,
  });

  /// Risorse mostrate; se null usa quelle localizzate di default.
  final List<EmergencyResource>? resources;
  final void Function(String phone)? onCall;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = resources ?? emergencyResourcesFor(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: Theme.of(context).colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(l10n.emergencyDisclaimer),
          ),
        ),
        const SizedBox(height: 8),
        for (final r in items)
          ListTile(
            title: Text(r.name),
            subtitle: Text('${r.phone}\n${r.description}'),
            isThreeLine: true,
            trailing: TextButton(
              onPressed: onCall == null ? null : () => onCall!(r.phone),
              child: Text(l10n.emCall),
            ),
          ),
      ],
    );
  }
}
