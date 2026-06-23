import 'package:flutter/material.dart';

/// Informativa privacy in-app. Rispecchia `docs/legal/privacy-policy.md`
/// (sintesi delle sezioni chiave). Local-first: nessun account obbligatorio,
/// nessun tracciamento, dati cifrati on-device, AI on-device.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text('Informativa sulla privacy',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('Ultimo aggiornamento: 2026-06-23 · bozza pre-rilascio',
              style: TextStyle(fontStyle: FontStyle.italic)),
          SizedBox(height: 16),

          _H('In breve'),
          Text('Open Well-Being è un\'app local-first: i tuoi dati (umore, diario, '
              'abitudini, profilo, conversazioni con l\'assistente) restano sul tuo '
              'dispositivo. Nessun account obbligatorio, nessuna pubblicità, nessun '
              'tracciamento. L\'assistente AI funziona interamente sul dispositivo.'),

          _H('Quali dati e dove'),
          Text('Umore e check-in, abitudini, profilo (in modalità ospite: solo gli '
              'obiettivi), e le conversazioni con "Livie" sono salvati localmente in un '
              'archivio cifrato (AES-256). Non raccogliamo nome, contatti, posizione, '
              'identificativi pubblicitari né dati analitici d\'uso.'),

          _H('Rete'),
          Text('L\'app funziona offline. Le uniche interazioni di rete sono: il download '
              'una tantum del modello AI da Hugging Face (un fornitore terzo, che può '
              'registrare dati tecnici come l\'IP secondo la sua informativa; nessun tuo '
              'dato personale è incluso), e l\'apertura del dialer per chiamare i numeri '
              'di emergenza. L\'inferenza dell\'assistente avviene in locale.'),

          _H('Niente profilazione, pubblicità o vendita'),
          Text('Non profiliamo a fini pubblicitari, non mostriamo annunci e non vendiamo '
              'né condividiamo i tuoi dati con terzi.'),

          _H('I tuoi controlli'),
          Text('Puoi esportare i tuoi dati e cancellarli del tutto ("Cancella tutti i '
              'dati") dalle Impostazioni. Disinstallando l\'app, i dati locali vengono '
              'rimossi.'),

          _H('Sicurezza'),
          Text('I dati locali sono cifrati a riposo (AES-256); la chiave è custodita nello '
              'storage sicuro del sistema. La protezione del dispositivo (blocco schermo, '
              'aggiornamenti) contribuisce alla sicurezza complessiva.'),

          _H('Minori e contatti'),
          Text('L\'app non richiede dati anagrafici e non è destinata alla raccolta di '
              'dati da minori. Per domande sulla privacy, usa il contatto indicato '
              'nell\'informativa completa del progetto.'),

          SizedBox(height: 16),
          Text('Questa è una sintesi. L\'informativa completa è nel repository del '
              'progetto (docs/legal/privacy-policy.md).',
              style: TextStyle(fontStyle: FontStyle.italic)),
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
