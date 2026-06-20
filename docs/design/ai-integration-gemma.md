# Design — Integrazione AI on-device (Gemma)

> Inferenza LLM **interamente sul dispositivo** (nessun server, nessun dato in uscita).
> _Stato: proposta del committente + note di revisione tecnica._

## Decisione

Eseguire un modello **Gemma** quantizzato direttamente sul telefono.
- ✅ Privacy 100% (i dati della chat non lasciano il dispositivo).
- ✅ Zero costi di infrastruttura per il manutentore.
- ✅ Funziona offline / in modalità ospite.

## Parametri di inferenza

| Parametro | Valore | Motivo |
|-----------|--------|--------|
| Temperature | 0.6 | Coerente con i protocolli di sicurezza, ma naturale/empatico. |
| Top_P | 0.9 | Fluidità del discorso. |
| Max output tokens | 150 | Risposte brevi e focalizzate. |

## Prompt template (Gemma)

Gemma 2 **non ha un ruolo "system" dedicato**: si inseriscono le istruzioni nel primo turno `user`.
```
<start_of_turn>user
[SYSTEM PROMPT di Livie]

Cronologia recente:
- Utente: ...
- Assistente: ...

Messaggio attuale dell'utente: ...<end_of_turn>
<start_of_turn>model
```

## Flusso dati (in-app)

```
[Input] ➔ [Salva in chat_history] ➔ [Costruisci prompt + storico] ➔ [Inferenza Gemma locale] ➔ [Risposta + salva]
```

## Boilerplate di riferimento

Vedi versione proposta dal committente (TS/Dart) — **valida solo come pseudo-logica di
orchestrazione**. ⚠️ L'endpoint `http://localhost:11434` (Ollama) **non** è il meccanismo di
produzione su mobile: vedi nota G1.

## Ottimizzazioni mobile

- **Quantizzazione INT4/INT8**: GGUF/`.task` a 4 bit → RAM ~1.8–2.2 GB invece di ~10 GB.
- **Warm-up**: micro-chiamata asincrona all'avvio per pre-caricare il modello ed evitare freeze al 1° messaggio.

---

## Note di revisione tecnica ⚠️

| # | Punto | Severità | Raccomandazione |
|---|-------|----------|-----------------|
| G1 | **Ollama (`localhost:11434`) non gira su uno smartphone** | 🔴 Alto | Ollama è desktop/server. Su device serve un runtime *embedded*: **MediaPipe LLM Inference** (Google AI Edge) per Android/iOS; per **Flutter** il pacchetto `flutter_gemma`; per **React Native** `llama.rn`/`react-native-executorch` (GGUF). Il pattern `localhost` vale solo in **sviluppo** (emulatore → host: `10.0.2.2` su Android). |
| G2 | **Gemma 9B è troppo grande per il mobile** | 🟠 Medio | Per il telefono usare **2B** (o varianti ~1B). 9B è realistico solo lato desktop/server. |
| G3 | **Guardrail ancora più critico con modello piccolo** | 🔴 **Critico** | Un 2B quantizzato segue le safety instruction in modo meno affidabile. Conferma A1: il filtro anti-crisi **deterministico client-side** è obbligatorio, a monte dell'inferenza. |
| G4 | **Duplicazione del messaggio corrente** | 🟢 Basso | Nel boilerplate il messaggio utente viene salvato, poi riletto in `history(5)` **e** aggiunto di nuovo come "Messaggio attuale" → appare due volte. Recuperare lo storico *prima* del salvataggio, o escludere l'ultimo. |
| G5 | **Download iniziale del modello (~1–2 GB)** | 🟠 Medio | Non si può "shippare" comodamente nel bundle store. Prevedere download al primo avvio (su Wi-Fi, con progress + ripresa), oppure modello molto piccolo incluso. Impatta UX onboarding. |
| G6 | **Batteria / calore / device datati** | 🟢 Medio | L'inferenza on-device è energivora. Prevedere fallback per dispositivi non compatibili (es. disabilitare la chat o usare BYO-key come alternativa opt-in). |
| G7 | **Streaming dei token** | 🟢 Basso | `stream:false` blocca fino a fine risposta. Lo streaming migliora molto la percezione di reattività (effetto "sta scrivendo"). |
| G8 | **Token di controllo nell'output** | 🟢 Basso | Ripulire eventuali `<end_of_turn>`/`<eos>` residui dalla risposta prima di mostrarla. |
