# Audit accessibilità — Open Well-Being

Audit tecnico (non con utenti) sullo stato attuale. Legenda: ✅ ok · 🟡 da migliorare.

## Etichette per screen reader (TalkBack/VoiceOver)
- ✅ Pulsanti-icona con `tooltip` (= label semantica): profilo, statistiche, invio chat,
  ferma audio, **play/pausa** (mini-player + lista soundscape, aggiunti in questo audit).
- ✅ Faccine umore: `Semantics(label:)` con lo stato; checkbox abitudini etichettate dal titolo;
  liste (articoli/esercizi/soundscape) con titolo testuale.

## Contrasto colore (WCAG)
- ✅ Testo scuro (`#3A332E`) su sfondo cream (`#FDFBF7`): contrasto ampio (~11:1).
- 🟡 Testo bianco su pulsanti terracotta (`#CB785C`): ~2.6:1 — sotto AA per testo normale
  (4.5:1), accettabile solo per testo grande/grassetto (≥3:1). I `FilledButton` usano testo
  grande/bold, quindi border-line OK; valutare un terracotta leggermente più scuro per i
  testi piccoli su sfondo colorato. (Decisione di brand.)

## Aree di tocco
- 🟡 Il `TextButton` "Scarica modello AI" usa `minimumSize: Size(0,32)` (< 48dp consigliati).
  Gli altri controlli (IconButton, ListTile, chip) rispettano i 48dp.

## Movimento / animazioni
- 🟡 Indicatore "Eliza sta scrivendo" (spinner) e animazioni `ExpansionTile` non controllano
  `MediaQuery.disableAnimations` ("riduci movimento"). Impatto basso; miglioria futura.

## Testo dinamico (font grandi)
- ✅ I form principali sono scrollabili (`SingleChildScrollView`) → reggono l'ingrandimento
  del testo senza overflow (vedi fix Piano 26). Da verificare le schermate dense a 200%.

## Da fare (follow-up)
- Riduci-movimento, area di tocco del bottone download, eventuale ritocco contrasto terracotta,
  test manuale con TalkBack su dispositivo, semantica riassuntiva del grafico Statistiche.
