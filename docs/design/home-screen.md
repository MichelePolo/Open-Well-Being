# Design — Home Screen (DashboardView)

> Dashboard principale. Layout pulito, prioritizzato dall'alto in basso.
> _Stato: proposta del committente (wireframe) + note di revisione tecnica._

## Wireframe

```
[ STATUS BAR ]
[ ICONA PROFILO ] (sx → Tab 4?)        [ ICONA STATISTICHE ] (dx → Tab 4)

1. BENVENUTO
   "Ciao, Marco" (serif, grande)
   "Come ti senti in questo momento?"

2. QUICK CHECK-IN (mood)
   [😭 Pessimo] [😟 No] [😐 Neutro] [🙂 Buono] [😍 Fantastico]   // → mood_score 1..5
   [ "Aggiungi dettagli e diario +" ]

   // se già fatto:
   "Umore registrato: Buono (11:30) • Tag: Lavoro, Caffè"
   [ Banner: "Vuoi sfogarti con Eliza in chat? 💬" ]

3. ABITUDINI DI OGGI
   Progresso: [====== 60% ======]
   [ ] 💧 Bere 2L d'acqua          [⏰ 09:00]
   [X] 🧘 Meditazione 5 min        [⏰ 14:00]
   [ ] 📖 Leggere 10 pagine        [⏰ 21:00]
   [ + Aggiungi una nuova abitudine ]

4. SUGGERIMENTO DEL GIORNO (micro-learning)
   "Gestire l'ansia da prestazione sul lavoro" • ⏱️ 3 min
   [ Leggi ora ]

[ BOTTOM NAV ]  HOME (attivo, salvia) | CHAT AI | LIBRERIA
```

## Note di implementazione
- **Scroll**: top bar e bottom nav fisse; sezioni 1-4 scorrono con bouncing physics.
- **Habit toggle**: `[ ]`→`[X]`, riga a opacità 60%, barra di progresso animata 300 ms.
- **Banner→Chat**: transizione al tab CHAT AI passando i tag del check-in come contesto Gemma.

---

## Note di revisione tecnica ⚠️

| # | Punto | Severità | Raccomandazione |
|---|-------|----------|-----------------|
| H1 | **Navigazione: 3 tab qui vs 4 tab nelle specifiche** | 🟠 Medio | §2 dichiara 4 tab (Routine/Companion/Learn/Progressi); qui la bottom nav ha 3 voci (Home/Chat/Libreria) e "Progressi" diventa un'icona in alto. **Decidere l'IA canonica** e allineare `specifiche.md`. |
| H2 | **Profilo e Statistiche puntano entrambi a Tab 4** | 🟠 Medio | Due icone → stessa destinazione è ambiguo. Probabile intento: Profilo→Impostazioni/Profilo, Statistiche→Analytics. Separare le destinazioni. |
| H3 | **Banner chat con umore "Buono"** | 🟠 Medio | Contraddice U1 (banner solo per mood 1-2). Decidere: banner *sempre* (ok, ma tono leggero) o *condizionale* al mood basso. Coerenza tra Home e flusso integrazione. |
| H4 | **Saluto "Ciao, Marco" in modalità ospite** | 🟢 Medio | Senza account il nome non esiste. Prevedere saluto generico ("Ciao 👋") o nickname locale opzionale. |
| H5 | **Emoji di sistema come scala mood** | 🟢 Basso | 😭😟😐🙂😍 rendono diversamente per OS/versione e non sono brand-consistent. Valutare **icone custom**; in ogni caso aggiungere label accessibili. |
| H6 | **Logica "Suggerimento del giorno" non specificata** | 🟢 Basso | Come si sceglie l'articolo? Proposta: in base a `selected_goals` + trigger/mood recenti. Da definire nel design di Tab 3 (Learn). |
| H7 | **Mock: 1/3 abitudini = 33%, non 60%** | 🟢 Basso | Incongruenza nel mock (una sola spunta ma barra 60%). La barra = completate/totali. Solo nota di coerenza visiva. |
