# Informativa sulla privacy — Eliza

_Ultimo aggiornamento: 2026-06-26_

> Eliza è l'app del progetto open-source "Open Well-Being". Questa informativa descrive il
> comportamento reale dell'app e verrà aggiornata se in futuro verranno aggiunti account, sync
> cloud o analytics.
>
> _Versione pubblicata anche in HTML: <https://michelepolo.github.io/Open-Well-Being/privacy-policy.html>_

## 1. In breve
Eliza è un'app **local-first**: i tuoi dati (umore, diario, abitudini, profilo,
conversazioni con l'assistente) restano **sul tuo dispositivo**. Non c'è un account obbligatorio,
non c'è pubblicità, non c'è alcun tracciamento. L'assistente AI funziona **interamente sul
dispositivo**: i messaggi della chat non vengono inviati a server esterni.

## 2. Titolare del trattamento
Eliza è un progetto open-source e gratuito, sviluppato da **Michele Polo** (sviluppatore
indipendente). Contatto: **michele.polo@gmail.com**.
Poiché l'app non raccoglie né trasmette dati personali (vedi §3 e §4), lo sviluppatore **non ha
accesso ad alcun dato** dell'utente.

## 3. Quali dati trattiamo e dove
Tutti i seguenti dati sono salvati **localmente** sul dispositivo, in un archivio cifrato
(AES-256), e non vengono trasmessi ad alcun server gestito dal Titolare:
- **Umore e check-in** (punteggio, data/ora, eventuali trigger e note del diario).
- **Abitudini** (titolo, frequenza, promemoria, storico di completamento).
- **Profilo**: obiettivi scelti e, **in modo facoltativo**, alcuni dati che fornisci tu
  (nome, cognome, data di nascita, pronome, occupazione). Servono a personalizzare l'assistente
  (es. rivolgersi a te per nome, con il pronome corretto). Nessun campo è obbligatorio e puoi
  modificarli o lasciarli vuoti in qualsiasi momento dal Profilo. Restano **solo sul dispositivo**.
- **Conversazioni con l'assistente "Eliza"** (elaborate on-device). I dati di profilo sopra possono
  essere passati al modello **in locale** per personalizzare le risposte; non lasciano il dispositivo.

Non raccogliamo indirizzo, contatti, posizione, identificativi pubblicitari, né dati
analitici d'uso. I dati anagrafici eventualmente forniti non vengono trasmessi ad alcun server.

## 4. Trattamenti che coinvolgono la rete
L'app è progettata per funzionare offline. Le uniche interazioni di rete sono:
- **Download del modello AI**: al primo utilizzo dell'assistente, l'app scarica il modello
  linguistico da **Hugging Face** (un fornitore terzo). Questa richiesta raggiunge i server di
  Hugging Face, che possono registrare dati tecnici (es. indirizzo IP) secondo la **loro**
  informativa privacy. **Nessun tuo dato personale** (umori, diario, chat) viene incluso in questa
  richiesta. Il download è una tantum.
- **Chiamata ai numeri di emergenza** (tap-to-call): l'app apre il dialer del telefono con il
  numero preselezionato; la chiamata è gestita dal sistema operativo e dal tuo operatore.

L'inferenza dell'assistente AI avviene **localmente**, senza inviare i messaggi in rete. Prima di
passare un messaggio al modello on-device, l'app rimuove comunque eventuali dati identificativi
(redazione PII) come misura prudenziale.

## 5. Assenza di profilazione, pubblicità e vendita dei dati
Non effettuiamo profilazione pubblicitaria, non mostriamo annunci e **non vendiamo né condividiamo**
i tuoi dati con terzi. (Ai sensi del CCPA: non vendiamo dati personali.)

## 6. Base giuridica e finalità (GDPR)
Il trattamento locale dei dati che inserisci ha la finalità di **fornirti il servizio** (tracciare
il tuo benessere e offrirti l'assistente). Poiché i dati non lasciano il dispositivo e non sono
accessibili al Titolare, il controllo resta interamente nelle tue mani.

## 7. Conservazione
I dati restano sul dispositivo finché non li elimini. Puoi cancellarli in qualsiasi momento
(vedi §8). La disinstallazione dell'app rimuove i dati locali.

## 8. I tuoi diritti e controlli in-app
- **Accesso/portabilità**: puoi **esportare i tuoi dati** dalle Impostazioni.
- **Cancellazione**: "Cancella tutti i dati" dalle Impostazioni rimuove tutto dall'archivio locale.
- Per i diritti GDPR/CCPA che richiedono il Titolare, usa il contatto in §2 (fermo restando che il
  Titolare non ha accesso ai tuoi dati locali).

## 9. Minori
La **chat con l'assistente Eliza è riservata agli utenti maggiorenni (18+)**: durante l'onboarding
viene richiesta la data di nascita e l'accesso alla chat è bloccato per chi non risulta maggiorenne
(o non ha indicato la data). Il resto dell'app (umore, abitudini, libreria di contenuti, diario) è
adatto anche a un pubblico più giovane. I dati anagrafici, inclusa la data di nascita, sono
**facoltativi** e restano **solo sul dispositivo**: non vengono trasmessi ad alcun server. L'app non
raccoglie consapevolmente dati da minori.

## 10. Sicurezza
I dati locali sono cifrati a riposo (AES-256); la chiave è custodita nello storage sicuro del
sistema. La sicurezza complessiva dipende anche dalla protezione del tuo dispositivo (blocco
schermo, aggiornamenti).

## 11. Modifiche
Eventuali modifiche a questa informativa saranno pubblicate in questa pagina con la nuova data di
aggiornamento. L'introduzione di funzioni opzionali (account, sync cloud) comporterà un
aggiornamento sostanziale prima della loro attivazione.

## 12. Contatti
Per domande sulla privacy: **michele.polo@gmail.com**.
