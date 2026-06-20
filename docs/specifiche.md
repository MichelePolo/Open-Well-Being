# Specifiche — Open Well-Being

> **Versione:** FREE / Open (nessuna monetizzazione)
> **Nome in codice:** Project Liven-Free (Open Well-Being)
> Questa specifica **sostituisce** la prima bozza con paywall e abbonamenti (vedi
> [ADR-001 in `analisi.md`](analisi.md#adr-001--prodotto-completamente-gratuito-no-monetizzazione)).

---

## 1. Visione e obiettivi

Offrire uno strumento **gratuito, inclusivo e privato** per il benessere mentale, la
gestione delle abitudini e il supporto emotivo tramite IA, **senza barriere economiche**.

Principi guida:

- **Gratis al 100%** — nessun paywall, banner, pop-up o countdown promozionale.
- **Privacy-first** — possibilità d'uso totalmente locale (dati solo sul dispositivo).
- **Trasparenza** — risolve alla radice le criticità reputazionali dell'app di riferimento
  ([Liven](riferimenti/liven.md)): niente attrito su pagamenti e disdette.

## 2. Architettura UI & filosofia

- Look **minimale e rilassante**: toni pastello caldi, sfumature tramonto, sfondi crema/bianco
  sporco per ridurre l'affaticamento visivo.
- **Bottom Navigation Bar** fissa a **3 tab**: **Home (Routine/Mood) · Chat (Companion) · Libreria (Learn)**.
  **Profilo** e **Statistiche/Progressi** sono icone nell'header (in alto). _(deciso 2026-06-20 — vedi R11)_
- Nessun elemento commerciale (banner, countdown, pop-up).

## 3. Onboarding semplificato (3 passaggi)

```
[Benvenuto & Mission] ➔ [Configurazione Profilo/Obiettivi] ➔ [Accesso Diretto alla Dashboard]
```

1. **Benvenuto** — presentazione + dichiarazione di trasparenza ("Un'app per te, gratis al 100% e privata").
2. **Scelta degli obiettivi** — aree su cui lavorare (Ansia, Produttività, Sonno, …); serve
   *esclusivamente* a personalizzare i suggerimenti di contenuti in Home.
3. **Account (opzionale)** — login Google/Apple **solo** per sincronizzare su più dispositivi.
   In assenza, si procede in **modalità ospite** (locale).

> Nessun quiz bloccante, nessuna barriera all'accesso.

## 4. Moduli funzionali (tutti gratuiti, accesso illimitato)

### Tab 1 — Routine & Mood Tracker (Home)

- **Mood Check-in giornaliero**
  - Selezione stato d'animo tramite icone o slider.
  - **Tagging dei trigger** (Lavoro, Relazioni, Sonno, Salute, …).
  - **Diario libero (journaling)**: scrittura senza limiti di caratteri né di numero di note giornaliere.
- **Habit Tracker illimitato**
  - Creazione di abitudini personalizzate **senza tetti massimi**.
  - **Promemoria via notifiche push locali**, gestite dal dispositivo (zero costi backend).

### Tab 2 — Companion AI (Assistente empatico)

- Chat di supporto basata su IA, istruita con approccio **CBT** (Terapia Cognitivo-Comportamentale).
- **Modello di integrazione (flessibile):** modelli open-source leggeri, API con piani gratuiti,
  on-device (Gemini Nano), oppure chiave API fornita dall'utente per uso intensivo. _(scelta da decidere — vedi analisi)_
- **Sicurezza / guardrail (REQUISITO CRITICO):** identificazione automatica di frasi legate a
  crisi gravi (autolesionismo, emergenza psichiatrica) → blocco del flusso normale e visualizzazione
  immediata di **linee di aiuto gratuite e numeri di emergenza nazionali**.
- **Output:** risposte brevi ed empatiche, mirate a riformulare i pensieri automatici disfunzionali,
  con rimando a esercizi pratici dell'app.

### Tab 3 — Learn & Soundscapes (libreria aperta)

- **Micro-learning**: articoli/pillole di psicologia comportamentale e strategie per l'ansia
  (lettura/ascolto in 3-5 min). Intero catalogo sbloccato dal giorno 1.
- **Audio player**: meditazione, rumore bianco, suoni della natura/binaurali. Riproduzione in
  **background** e controllo da **lock screen**. Nessuna pubblicità né blocco premium.

### Tab 4 — Progressi & Statistiche

- **Calendario dell'umore**: storico completo (settimane/mesi/anni).
- **Correlazioni avanzate**: grafici trigger↔umore
  (es. "Nelle ultime 3 settimane, l'80% dei giorni 'No' è coinciso con sonno insufficiente").
- **Gamification**: streak (giorni consecutivi) e contatore check-in.

## 5. Requisiti tecnici (Zero-Budget / Local-first)

- **Frontend:** Flutter *oppure* React Native (cross-platform iOS/Android). _(da decidere)_
- **Storage primario (local-first):** Hive *oppure* SQLite sul dispositivo. In modalità ospite,
  diario e mood **non lasciano mai il telefono**. _(da decidere)_
- **Backend sync (opzionale):** Supabase (Free) *oppure* Firebase (Free), attivo solo con account. _(da decidere)_
- **AI orchestration:** modello open-source leggero (es. Llama 3) su serverless economico, *oppure*
  on-device (Gemini Nano), *oppure* BYO-API-key. _(da decidere)_

## 6. Requisiti non funzionali

- **Privacy & compliance:** GDPR (UE) e CCPA (USA).
- **Crittografia:** in transito (HTTPS/TLS) e a riposo (AES-256) per i diari, almeno per i dati sincronizzati.
- **Anonimizzazione:** nessun dato personale identificativo inviato alle API LLM esterne; log anonimizzati.
- **Costo di gestione:** tendente a zero per lo sviluppatore (local-first + piani free).

## 7. Esclusioni esplicite (rispetto all'app originale)

- ❌ Stripe, Apple In-App Purchase, Google Play Billing.
- ❌ Paywall, timer offerte, pop-up commerciali.
- ❌ Logica backend di permessi (Premium vs Free).
- ❌ Sezione "Gestione Abbonamento" → sostituita da pagina **"Info sul Progetto"**.

## 8. Glossario

| Termine | Significato |
|---------|-------------|
| **Local-first** | I dati risiedono primariamente sul dispositivo; il cloud è opzionale. |
| **Modalità ospite** | Uso senza account: tutti i dati restano locali. |
| **Trigger** | Fattore d'influenza associato a un mood (Lavoro, Sonno, …). |
| **CBT** | Cognitive Behavioral Therapy — Terapia Cognitivo-Comportamentale. |
| **Guardrail** | Controllo di sicurezza che intercetta contenuti di crisi nella chat AI. |
| **Soundscape** | Traccia audio ambientale (rumore bianco, natura, binaurale). |
| **Streak** | Giorni consecutivi di utilizzo. |
