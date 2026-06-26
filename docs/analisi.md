# Analisi tecnica — Open Well-Being

> Scelte architetturali, tecnologie, trade-off e decisioni.
> Ogni decisione è riconducibile a un requisito in [`specifiche.md`](specifiche.md).

---

## 1. Dominio e modello concettuale

Entità principali (bozza, da raffinare in fase di data design):

- **User / Profile** — obiettivi scelti, preferenze; può essere *ospite* (nessun record remoto) o *autenticato*.
- **MoodEntry** — timestamp, livello d'umore, lista di **Trigger**, nota di diario opzionale.
- **Trigger** — categoria (Lavoro, Relazioni, Sonno, Salute, …); tassonomia estendibile.
- **JournalEntry** — testo libero, eventualmente collegato a un MoodEntry.
- **Habit** — definizione (nome, frequenza, promemoria) + **HabitLog** (completamenti giornalieri).
- **LearnContent** — articolo/audio (categoria, durata, media).
- **Soundscape** — traccia audio ambientale.
- **ChatMessage / Conversation** — cronologia con il Companion AI (locale per default).
- **Streak / Stats** — derivabili dai log (non necessariamente persistite).

Relazioni chiave: `MoodEntry —* Trigger`, `MoodEntry —1 JournalEntry?`, `Habit —* HabitLog`.
Le statistiche di Tab 4 sono **query aggregate** su MoodEntry/Trigger/HabitLog.

## 2. Architettura proposta — Local-first

```
┌─────────────────────────────────────────────┐
│                 APP MOBILE                    │
│  UI (4 tab)  │  State mgmt  │  Domain logic    │
│                    │                           │
│            ┌───────┴────────┐                  │
│            │  Local DB       │  ◀── source of   │
│            │  (Hive/SQLite)  │      truth        │
│            └───────┬────────┘                  │
└────────────────────┼──────────────────────────┘
        (opzionale, solo se account)  │
                     ▼                 ▼
            ┌─────────────┐   ┌──────────────────┐
            │ Sync backend │   │ AI proxy/function │
            │ (Supa/Fire)  │   │ (anonimizza+chiama │
            │              │   │  LLM, protegge key)│
            └─────────────┘   └──────────────────┘
```

- **Source of truth = device.** Il cloud è una *replica opzionale* per la sync multi-dispositivo.
- L'**AI proxy** non è opzionale se si usa un LLM remoto: serve a (a) proteggere le chiavi API e
  (b) **anonimizzare** il payload prima di inviarlo all'LLM. Si evita sull'on-device (Gemini Nano) o su BYO-key.

## 3. Stack tecnologico — decisioni aperte

| Ambito | Opzioni | Stato |
|--------|---------|-------|
| Frontend | Flutter vs React Native | ⏳ da decidere |
| Storage locale | Hive vs SQLite (Drift/sqflite) | ⏳ da decidere |
| Sync backend | Supabase vs Firebase | ⏳ da decidere |
| AI model | OSS serverless (Llama 3) vs on-device (Gemini Nano) vs BYO-key | ⏳ da decidere |

Criteri di scelta proposti (da validare): privacy, costo a regime, complessità, ecosistema
di librerie per audio in background e notifiche locali.

## 4. Decisioni (ADR)

### ADR-001 — Prodotto completamente gratuito (no monetizzazione)
**Contesto:** le app commerciali di riferimento del settore sono criticate per pricing opaco e disdette difficili.
**Decisione:** rimuovere ogni modulo di pagamento (paywall, IAP, Stripe, entitlement Premium/Free).
**Conseguenze:** ✅ niente backend di permessi né integrazioni billing; ✅ meno attrito utente;
✅ reputazione/trasparenza; ⚠️ serve un modello di sostenibilità dei costi AI (vedi rischi).

### ADR-002 — Architettura Local-first con cloud opzionale
**Contesto:** dati sanitari sensibili + obiettivo costo ~zero + promessa di privacy.
**Decisione:** device come source of truth; modalità ospite 100% locale; sync solo su account.
**Conseguenze:** ✅ privacy e costi; ⚠️ complessità di **sync/merge** quando si introdurrà l'account
(conflitti, migrazione da ospite→account); ⚠️ backup/ripristino a carico dell'utente in modalità ospite.

### ADR-003 — AI Companion con Gemma on-device
**Contesto:** servizio AI gratuito, privato, sostenibile a costo zero.
**Decisione:** inferenza Gemma (2B, quantizzato INT4) eseguita **sul dispositivo** tramite runtime
embedded (MediaPipe LLM / `flutter_gemma` / `llama.rn`). **No Ollama in produzione** (vedi G1).
**Conseguenze:** ✅ chiude R2 e R3; ✅ offline; ⚠️ modello debole → guardrail deterministico
obbligatorio (G3); ⚠️ download modello ~1–2 GB (G5); ⚠️ batteria/compatibilità device (G6).

### ADR-004 — Astrazione dei provider AI (Gemma default + opzioni vendor)
**Contesto:** richiesta di poter usare AI "locale dei big vendor" (Gemini del telefono, app Claude).
**Decisione:** interfaccia `AIProvider` (Strategy) con Gemma on-device come default universale, e
provider opzionali: **Apple Foundation Models** (iOS), **Gemini Nano via ML Kit** (Android, dove
supportato), **BYO-key cloud** (Anthropic/Google/OpenAI). **Non** è possibile usare l'app consumer
installata come motore (nessuna API inter-app). **Claude non ha modello on-device** (solo cloud).
**Conseguenze:** ✅ flessibilità e scelta utente; ⚠️ BYO-key rompe local-first → consenso esplicito (P2);
⚠️ guardrail deve stare *sopra* il provider (P1); ⚠️ frammentazione capacità/disponibilità (P3/P4).
Vedi `docs/design/ai-provider-abstraction.md`.
**BYO-key cloud: confermato IN SCOPE come opt-in** (committente, 2026-06-20) — disattivato di
default, attivabile dall'utente dietro consenso esplicito; non fa parte del percorso local-first di default.

### ADR-005 — Frontend in Flutter
**Contesto:** scelta cross-platform che condiziona runtime AI, DB, audio e notifiche.
**Decisione (2026-06-20):** **Flutter** (Dart). Stack conseguente: Hive (cifrato con `HiveAesCipher` +
`flutter_secure_storage`), `flutter_gemma` per l'on-device, `just_audio`+`audio_service` per l'audio
background/lock screen, `flutter_local_notifications` per i promemoria, state management Riverpod/Bloc.
**Conseguenze:** ✅ minor attrito sulle feature richieste; sblocca il piano di implementazione.

## 5. Rischi e questioni aperte

| # | Rischio / questione | Impatto | Note |
|---|---------------------|---------|------|
| R1 | **Sicurezza AI in crisi (autolesionismo)** | 🔴 Critico | Guardrail non opzionale. **Non può dipendere solo dall'LLM** (single point of failure, vedi A1): serve filtro deterministico client-side + schermata emergenza nativa con numeri localizzati. Disclaimer "non è un servizio medico". Da trattare per primo. |
| R8 | **Cifratura a riposo non automatica** | 🔴 Alto | Hive/MMKV in chiaro di default: il requisito AES-256 (NFR §6) richiede `HiveAesCipher`/SQLCipher con chiave in secure storage. Vedi D1. |
| R2 | ~~**Anonimizzazione payload LLM**~~ | 🟢 Risolto | Chiuso da ADR-003: con Gemma on-device i dati non lasciano il dispositivo, niente payload verso LLM esterni. |
| R3 | ~~**Sostenibilità costi AI**~~ | 🟢 Risolto | Chiuso da ADR-003: inferenza on-device = zero costi server. (Resta R9: download modello.) |
| R9 | **Download/peso modello on-device** | 🟠 Medio | ~1–2 GB al primo avvio (G5) + impatto batteria/device datati (G6). Prevedere download su Wi-Fi e fallback. |
| R10 | **Validità statistica degli insight locali** | 🟠 Medio | Correlazioni/percentuali su campioni piccoli sono fuorvianti (U3). Soglia minima di campioni prima di mostrare un insight; niente dati "stimati" presentati come reali (U2). |
| R11 | ~~**Architettura dell'informazione non allineata**~~ | 🟢 Risolto | Deciso (2026-06-20): **3 tab** (Home/Chat/Libreria) + Profilo e Statistiche come icone in header. Banner chat: **solo umore basso 1-2** (chiude anche H3). `specifiche.md` allineato. |
| R12 | **Costo banda streaming audio** | 🔴 Alto | L'egress free di Supabase/Firebase si esaurisce con pochi utenti (AU1): l'audio è l'unica feature che rompe "costo zero + offline". Valutare CDN a egress gratuito, bitrate basso, download-and-cache. |
| R13 | **Licenze contenuti audio** | 🔴 Alto | Tracce devono essere royalty-free/CC (AU2). Tracciare fonte e licenza per ogni brano. |
| R4 | **Sync ospite→account** | 🟠 Medio | Migrazione dati locali al primo login; gestione conflitti. |
| R5 | **Tensione persuasione vs trasparenza** | 🟢 Risolto | Rimossi countdown/paywall: la tensione dell'FSD v1 non sussiste più nella versione FREE. |
| R6 | **Compliance dati sanitari** | 🟠 Medio | GDPR/CCPA; valutare se i mood/diari rientrano in categorie speciali (salute) → base giuridica e crittografia. |
| R7 | **Audio in background + lock screen** | 🟢 Basso | Vincolo tecnico noto su iOS/Android; influenza la scelta del framework/librerie. |

## 6. Prossimi passi proposti

1. **Decidere lo stack** (le 4 righe della tabella §3) — sblocca tutto il resto.
2. **Design del guardrail AI** (R1) — è il requisito più rischioso, va affrontato presto.
3. **Data model locale** dettagliato (schema Hive/SQLite) per mood, journal, habit.
4. Solo dopo: prototipo UI dei 4 tab.
