import 'package:flutter/material.dart';

class InfoPage extends StatelessWidget {
  const InfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Info sul Progetto')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text('Open Well-Being', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 12),
          Text('Un\'app gratuita e open-source per il benessere mentale. '
              'I tuoi dati restano sul tuo dispositivo: nessun account obbligatorio, '
              'nessuna pubblicità, nessun tracciamento.'),
          SizedBox(height: 16),
          Text('Privacy', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('In modalità ospite i tuoi diari e umori non lasciano mai il telefono.'),
          SizedBox(height: 16),
          Text('Importante', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('Open Well-Being non è un servizio medico né un servizio di emergenza. '
              'In caso di crisi, contatta un professionista o i numeri di emergenza.'),
        ],
      ),
    );
  }
}
