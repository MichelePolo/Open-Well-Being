# Design — UI/UX Chat (Eliza) & Mood Tracker

> Linguaggio visivo condiviso: toni caldi, animazioni fluide, stress visivo azzerato.
> _Stato: proposta del committente + note di revisione tecnica._

---

## PARTE 1 — Chat UI (Eliza)

Sensazione target: parlare con un amico fidato, non con un bot di assistenza.

### Layout (dall'alto in basso)
1. **Header fluido** — avatar a cerchio con gradiente pesca/arancio che **pulsa** durante
   l'elaborazione (sostituisce i tre puntini). Stato: "Eliza • Al tuo fianco", font sans-serif morbido.
2. **Area conversazione** — sfondo crema `#FDFBF7` (no bianco puro).
   - Bubble utente: a destra, terracotta chiaro o salvia, testo bianco, angoli molto arrotondati.
   - Bubble Eliza: a sinistra, senza bordo rigido, grigio-azzurro chiarissimo/trasparente, interlinea generosa.
3. **Input area (fissa in basso)** — barra arrotondata che cresce fino a 5 righe.
   Bottone invio: freccia/aeroplanino in cerchio pesca; **disabilitato a campo vuoto**.

### Micro-interazioni
- **Ingresso messaggi**: fade-in + scale dall'angolo inferiore, ~200 ms.
- **Haptic feedback**: micro-vibrazione all'invio e alla comparsa della risposta.

---

## PARTE 2 — Mood Tracker (logica visiva)

Selettore temporale in alto: **[Settimana] [Mese] [Anno]**.

### A. Mood Line Chart
- **X**: giorni del periodo. **Y**: icone degli stati d'animo (non numeri).
- Giorni senza check-in: linea **tratteggiata** tra i punti noti.

### B. Trigger Analytics ("nuvola" di fattori)
- Conta la frequenza dei tag in `triggers` nel periodo.
- Top 5 come **pillole**; dimensione ∝ frequenza.
- **Colore dinamico**: tag con `mood_score` medio basso (1-2) → ambra (stress);
  medio alto (4-5) → verde salvia (positivo).

### C. Insight Engine locale
- Riquadro di testo generato **localmente** che incrocia Habit + Mood.
- Esempio: `if (meditazione_completata && mood_medio >= 4) → "...umore più alto del 30%..."`.

---

## Integrazione tra i moduli

Dopo un check-in con `mood_score` 1 o 2 → banner discreto: *"Ti va di parlarne 5 minuti con Eliza?"*.
Al tap → Chat UI con **contesto pre-popolato** per Gemma:
```
Nota di sistema: Oggi l'utente ha registrato un umore molto basso a causa di:
"Mancanza di sonno", "Lavoro". Tienine conto se l'utente decide di parlarne.
```
Tutto on-device, esperienza unica e coerente.

---

## Note di revisione tecnica ⚠️

| # | Punto | Severità | Raccomandazione |
|---|-------|----------|-----------------|
| U1 | **Banner mood-basso → chat = percorso sensibile** | 🔴 Alto | Convoglia utenti in giornata difficile verso l'AI. Il **guardrail anti-crisi** (A1/G3) deve coprire *anche* questo ingresso. Considerare un tono del banner non pressante e un "no, grazie" sempre disponibile. |
| U2 | **Linea tratteggiata = "stima" è disonesto sul dato** | 🟠 Medio | Interpolare un umore mai registrato presenta dati inventati come reali. Mostrare il **vuoto come vuoto** (gap/tratteggio neutro = "nessun dato"), non come valore stimato. Onestà del dato in un'app di salute. |
| U3 | **"+30%" hardcoded + campioni piccoli** | 🟠 Medio | La percentuale va **calcolata** dai dati reali, e l'insight mostrato solo oltre una **soglia minima di campioni** (es. ≥5 giorni con quell'abitudine). Altrimenti l'engine produce correlazioni spurie ("insight" falsi da 2 giorni di dati). |
| U4 | **Colore come unico segnale (stress/positivo)** | 🟢 Medio | Ambra vs salvia esclude i daltonici. Aggiungere **icona/etichetta** (es. ▲/▼ o "stress"/"positivo") oltre al colore. |
| U5 | **Contrasto testo bianco su pastello** | 🟢 Medio | Bianco su terracotta/salvia *chiari* può fallire il contrasto WCAG (AA 4.5:1). Verificare i contrasti reali. |
| U6 | **Reduce-motion / accessibilità animazioni** | 🟢 Basso | Rispettare l'impostazione di sistema "riduci movimento": disabilitare fade/scale/pulse per chi ne soffre (motion sickness). |
| U7 | **Trigger con campione minimo** | 🟢 Basso | Anche il colore della pillola trigger dovrebbe richiedere un minimo di occorrenze prima di etichettare un tag come "stress/positivo". |
