# Design — Astrazione dei provider AI (backend intercambiabili)

> Domanda del committente: "possiamo usare un client AI locale dei big vendor
> (es. Gemini del telefono su Android, o l'app Claude se installata)?"
> _Stato: analisi di fattibilità + design proposto._

## Fattibilità reale (chiarimento importante)

| Opzione | Fattibile | Dettaglio |
|---------|-----------|-----------|
| **Modello di sistema on-device** | ✅ parziale | **iOS**: Apple **Foundation Models framework** (Apple Intelligence) — LLM on-device chiamabile dall'app su device supportati. **Android**: **Gemini Nano** via **ML Kit GenAI APIs** (task specifici: summarize/rewrite/proofread) o AICore — accesso più vincolato e dipendente dal device; non una chat libera universale. |
| **Usare l'app consumer installata** (Gemini app / Claude app / ChatGPT app) come motore | ❌ no | iOS/Android isolano le app: **nessuna API inter-app** per inviare un prompt all'app di un vendor e ricevere il testo. Non ci si può "appoggiare" all'app installata. |
| **BYO API key cloud** (utente fornisce la propria chiave) | ✅ sì | Anthropic/Google/OpenAI via API cloud. **Non è locale**: i dati escono dal dispositivo → richiede consenso esplicito; rompe "i dati non lasciano mai il telefono". |
| **Gemma on-device (nostro)** | ✅ sì | Già deciso in ADR-003: runtime embedded, default universale. |

> **Nota su Claude:** non esiste un modello Claude on-device. Claude è esclusivamente
> cloud (Messages API di Anthropic). Un "Claude locale" non è una cosa che esiste; l'unico
> "Claude" possibile è la sua chiave API in cloud (opzione BYO-key).

## Design proposto — interfaccia `AIProvider` (pattern Strategy)

Astrarre il backend dietro un'unica interfaccia, con implementazioni selezionabili per
disponibilità e preferenza utente:

```
            ┌──────────────────────────────────────────┐
            │  CRISIS GUARDRAIL (deterministico)        │  ← SEMPRE, sopra tutto
            └───────────────────┬──────────────────────┘
                                ▼
                        interface AIProvider
                        ├─ generate(prompt, history): Stream<token>
                        └─ isAvailable(): bool
                                ▲
   ┌──────────────┬─────────────┼───────────────┬─────────────────┐
   │ GemmaLocal   │ AppleFM     │ GeminiNano    │ BYOKeyCloud      │
   │ (default,    │ (iOS, se    │ (Android, se  │ (Anthropic/      │
   │  universale) │  supportato)│  supportato)  │  Google/OpenAI)  │
   └──────────────┴─────────────┴───────────────┴─────────────────┘
```

- **Default**: Gemma on-device (ADR-003) — funziona ovunque, offline, privato.
- **Opt-in "usa l'AI di sistema"**: Apple Foundation Models (iOS) / Gemini Nano (Android) dove disponibile — on-device, gratis, privato.
- **Opt-in "usa la mia chiave"** (BYO-key): cloud, potente, ma con **avviso privacy esplicito** (i dati escono dal dispositivo). ✅ **Confermato in scope come opt-in** (committente): off di default, attivabile dall'utente con consenso.
- Selezione automatica del miglior provider disponibile + override manuale in Impostazioni.

## Vincoli e implicazioni

| # | Punto | Note |
|---|-------|------|
| P1 | **Guardrail sopra il provider** | Il filtro anti-crisi deterministico (A1/G3) gira *prima* e *indipendentemente* dal provider scelto: un modello di sistema o BYO-key non garantisce le nostre safety. |
| P2 | **BYO-key rompe la privacy local-first** | Consenso esplicito, schermata dedicata, chiave in secure storage; chiarire nella privacy policy che i dati vanno al vendor. |
| P3 | **Frammentazione capacità** | I provider hanno API/feature diverse (streaming, system role, token limit). L'interfaccia deve esporre il minimo comune denominatore + capability flags. |
| P4 | **Disponibilità per device/OS** | Apple FM solo su device Apple Intelligence; Gemini Nano solo su alcuni Android. `isAvailable()` deve degradare con grazia su Gemma. |
| P5 | **Prompt template per provider** | Il system prompt CBT va adattato al formato di ciascun modello (Gemma usa i control token; altri usano un ruolo system). Mantenere il *contenuto* unico, adattare il *formato*. |
| P6 | **Niente app-as-backend** | Non promettere "usa la tua app Gemini/Claude installata": non è tecnicamente realizzabile. |
