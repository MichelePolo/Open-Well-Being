import 'package:flutter/material.dart';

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

/// ⚠️ Risorse di emergenza di DEFAULT (Italia) — da VERIFICARE e localizzare
/// prima del rilascio. Non sostituiscono i servizi di emergenza ufficiali.
const List<EmergencyResource> defaultEmergencyResources = [
  EmergencyResource(
    name: 'Emergenza (UE)',
    phone: '112',
    description: 'Numero unico di emergenza.',
  ),
  EmergencyResource(
    name: 'Telefono Amico Italia',
    phone: '02 2327 2327',
    description: 'Ascolto per chi si sente solo o in difficoltà.',
  ),
  EmergencyResource(
    name: 'Samaritans Onlus',
    phone: '06 77208977',
    description: 'Supporto per chi è in crisi.',
  ),
  EmergencyResource(
    name: 'Telefono Azzurro (minori)',
    phone: '19696',
    description: 'Ascolto e aiuto per bambini e adolescenti.',
  ),
];

class EmergencySupport extends StatelessWidget {
  const EmergencySupport({
    super.key,
    this.resources = defaultEmergencyResources,
    this.onCall,
  });
  final List<EmergencyResource> resources;
  final void Function(String phone)? onCall;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: Theme.of(context).colorScheme.errorContainer,
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Non sono un servizio di emergenza né un sostituto di un medico. '
              'Se stai pensando di farti del male, contatta subito qualcuno che può aiutarti.',
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final r in resources)
          ListTile(
            title: Text(r.name),
            subtitle: Text('${r.phone}\n${r.description}'),
            isThreeLine: true,
            trailing: TextButton(
              onPressed: onCall == null ? null : () => onCall!(r.phone),
              child: const Text('Chiama'),
            ),
          ),
      ],
    );
  }
}
