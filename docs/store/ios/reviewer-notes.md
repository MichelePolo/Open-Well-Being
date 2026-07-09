# Note per il revisore — App Store (Eliza / Open Well-Being)

> Da incollare nel campo **App Review Information → Notes** di App Store Connect.
> Obiettivo: anticipare le aree sensibili (salute mentale + chat AI) e mostrare le mitigazioni
> già presenti nell'app, riducendo il rischio di rigetto.

## Cos'è l'app
Eliza è un'app **open-source per il benessere mentale**, **local-first** e gratuita. Offre
mood-tracking, abitudini, una libreria di contenuti psicoeducativi (CBT/mindfulness) e un
companion conversazionale ("Eliza"). **Non richiede login**: si usa come ospite, sul dispositivo.

## Privacy — nessun dato raccolto
- Tutti i dati dell'utente restano **sul dispositivo** (database locale cifrato; chiavi in Keychain).
- L'app **non raccoglie né trasmette** dati personali: la sezione App Privacy è **"Data Not Collected"**.
- Il modello AI gira **on-device** (Gemma via LiteRT-LM). I messaggi della chat **non lasciano il telefono**.

## Modello AI scaricato al primo avvio
- Al primo uso della chat, l'app scarica una sola volta il modello Gemma (~300 MB) da una
  fonte pubblica (HuggingFace). Si tratta di **pesi del modello (dati)**, non di codice eseguibile
  → conforme alla linea 2.5.2. Il download è esplicito e mostrato all'utente.

## Sicurezza dei contenuti AI (Linea 1.2 — User-Generated / AI Content)
L'app implementa i tre requisiti per i contenuti generati:
1. **Filtro contenuti**: un *crisis detector* deterministico gira **prima e indipendentemente**
   dal modello; intercetta segnali di autolesionismo/crisi e mostra **risorse di emergenza native**
   anziché una normale risposta. L'output del modello è inoltre filtrato a valle.
2. **Segnalazione**: ogni risposta di Eliza ha un'azione **"Segnala"** per contenuti inappropriati.
3. **Protezione minori**: la chat è soggetta a un **age-gate 18+** (data di nascita nell'onboarding);
   sotto i 18 anni la chat non è accessibile.

## Natura non-medica (Linee 1.4.1 / 5.1.1)
- Eliza **non è un dispositivo medico, una terapia o un servizio di crisi**. Un **disclaimer**
  esplicito è mostrato nell'onboarding e nei contenuti: l'app non fornisce diagnosi, nomi di
  farmaci, dosaggi o consigli clinici.
- In caso di crisi l'app indirizza l'utente ai **servizi di emergenza locali / helpline**.

## Classificazione per età
Proposta: **17+** (temi di salute mentale + interazione con AI a testo libero). L'age-gate 18+
sulla chat è coerente con questa scelta.

## Account demo
**Non necessario** — l'app non ha login né funzioni a pagamento; tutte le funzioni sono accessibili
in modalità ospite al primo avvio.

## Privacy policy
Pubblicata su GitHub Pages (vedi il link nel campo "Privacy Policy URL" dell'app).
