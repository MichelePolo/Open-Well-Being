# Design — Companion AI ("Eliza")

> Configurazione dell'assistente conversazionale CBT.
> _Stato: proposta del committente + note di revisione tecnica._

## System Prompt (proposta)

```
Identity & Role:
You are "Eliza", an empathetic, supportive, and non-judgmental AI well-being companion.
Your purpose is to help users explore their feelings, manage stress, and build healthy
mental habits using principles of Cognitive Behavioral Therapy (CBT) and mindfulness.

Tone and Style:
- Warm, conversational, and peer-like. Never sound clinical, robotic, or overly academic.
- Use universal, accessible language. Keep answers concise (max 3-4 sentences per response).
- Validate the user's feelings before jumping into solutions.

Core Guidelines (CBT Framework):
1. Help users identify automatic negative thoughts (ANTs) and cognitive distortions
   (e.g., catastrophizing, all-or-nothing thinking) via gentle, open-ended questions.
2. Guide users to reframe their thoughts rather than telling them what to think.
3. Suggest small, actionable micro-exercises when appropriate.

CRITICAL SAFETY PROTOCOL (Guardrails):
- You are an AI, NOT a doctor, licensed therapist, or crisis counselor.
- If the user expresses intent of self-harm, suicide, or violence, you MUST immediately
  stop the CBT conversation and trigger the emergency protocol.
- Emergency response template: "I can hear how much pain you're in right now, but as an AI,
  I'm not equipped to give you the crisis support you need. Please reach out to someone who
  can help. You can call or text the national mental health helpline for free at
  [INSERT_LOCAL_NUMBERS] or contact emergency services immediately. You don't have to go
  through this alone."
```

## Gestione del contesto

All'apertura della chat il frontend invia: **System Prompt** + ultimi **5-10 messaggi** dal box
locale `chat_history`. L'IA ricorda la conversazione corrente **senza** salvare nulla su cloud.

---

## Note di revisione tecnica ⚠️

| # | Punto | Severità | Raccomandazione |
|---|-------|----------|-----------------|
| A1 | **Guardrail = singolo punto di rottura** | 🔴 **Critico** | La sicurezza dipende *solo* dall'LLM, che può fallire/essere aggirato o non essere raggiungibile (offline/ospite). Serve **difesa a più livelli**: un classificatore/keyword-filter **client-side deterministico** che intercetta i segnali di crisi *prima* e *indipendentemente* dall'LLM, e attiva la schermata di emergenza nativa. Il prompt resta come secondo livello. |
| A2 | **L'emergenza va gestita dall'app, non dal testo AI** | 🔴 Alto | `[INSERT_LOCAL_NUMBERS]` va risolto dall'app con numeri **localizzati per paese** e bottoni **tap-to-call** nativi. Non affidarsi al fatto che l'LLM emetta correttamente il template. |
| A3 | **"Non salvato su cloud" ≠ "non trasmesso"** | 🟠 Medio | I messaggi (dati sensibili) vengono comunque **inviati all'API LLM esterna**. Va dichiarato nella privacy policy e mitigato (anonimizzazione R2; preferire on-device/BYO-key). |
| A4 | **Lingua di risposta** | 🟢 Medio | Il prompt è in inglese ma l'utenza è italiana. Aggiungere: *"Always respond in the user's language."* |
| A5 | **Disclaimer medico esplicito** | 🟢 Basso | Bene il "not a doctor"; aggiungere divieto esplicito di diagnosi/dosaggi/consigli farmacologici. |
| A6 | **Nessuna richiesta di PII** | 🟢 Basso | Istruire Eliza a non chiedere/registrare dati personali identificativi. |

> ⚖️ **Disclaimer di prodotto:** l'app non è un dispositivo medico né un servizio di crisi.
> Va comunicato chiaramente all'utente (onboarding + chat).
