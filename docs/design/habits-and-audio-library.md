# Design — Modulo Abitudini (Tab 1) & Libreria Audio (Tab 3)

> _Stato: proposta del committente + note di revisione tecnica._

---

## PARTE 1 — AddHabitScreen (creazione abitudine)

Schermata modale a basso attrito.

### UI / Flusso
- **Testo principale**: "Cosa vuoi far diventare un'abitudine?" (placeholder: Bere acqua, Meditare…).
- **Categoria** (pillole orizzontali, icona + colore predefiniti):
  - 🧘 Salute Mentale (verde salvia) · 🏃 Corpo e Sport (terracotta)
  - 📖 Produttività (carta da zucchero) · 🛌 Riposo (viola notte)
- **Frequenza**: [Ogni giorno] | [Personalizzato] (giorni specifici: Lun/Mer/Ven…).
- **Promemoria**: switch "Ricevi un promemoria" → time picker nativo (es. 21:00).

### Notifiche locali (costo zero)
- Libreria: `flutter_local_notifications` / `react-native-push-notification`.
- **Scheduling** al salvataggio in base a giorni+orario, registrato nel SO.
- **Auto-cancel**: se l'abitudine è completata prima del promemoria, la notifica del giorno è annullata.

### Note di revisione ⚠️
| # | Punto | Severità | Raccomandazione |
|---|-------|----------|-----------------|
| HB1 | **Schema `habit_tracker` da estendere** | 🟠 Medio | I campi `category`, giorni di frequenza, `reminder_enabled`, `reminder_time` non sono nello schema (vedi `database-locale.md`). Allineare lo schema. Categoria = enum (coerente con D5). |
| HB2 | **Limite iOS di 64 notifiche pendenti** | 🟠 Medio | iOS limita le notifiche locali in coda a 64. Con molte abitudini ricorrenti si satura: pianificare a finestra mobile (es. prossimi N giorni) e ri-schedulare, non "infinito". |
| HB3 | **Permessi notifiche** | 🟢 Medio | iOS e Android 13+ richiedono permesso runtime. Gestire il diniego senza rompere l'abitudine (resta usabile senza promemoria). |
| HB4 | **Undo completamento + DST/fuso** | 🟢 Basso | Se l'utente annulla la spunta, ri-pianificare la notifica. Usare orari locali consapevoli di cambio ora legale. |

---

## PARTE 2 — LibraryView (libreria audio, Tab 3)

Centro relax: meditazione, rumore bianco/sonno, focus.

### Layout
- **Filtri** orizzontali: [Tutti] [Sonno] [Focus] [Meditazione].
- **Griglia di card**: titolo, categoria, durata, copertina pastello astratta.
- **Mini-player** dinamico: barra fissa sopra la bottom nav (titolo, play/pause, progress sottile).

### Storage audio — strategia ibrida (proposta)
1. **Streaming da cloud free** (Supabase/Firebase Storage o CDN pubblica): scarica il flusso al Play
   per non gonfiare il bundle app (evitare >500 MB di assets).
2. **Catalogo metadati locale** (`library_content`, JSON on-device) per evitare chiamate API a ogni apertura:
```json
[
  { "track_id": "audio_focus_01", "title": "Onde Gamma per Studio",
    "category": "focus", "duration": "20:00",
    "audio_url": "https://…", "cover_url": "https://…" }
]
```

### Background audio
- `just_audio` + `audio_service` (Flutter) / `react-native-track-player` (RN).
- Aggancio ai controlli multimediali del SO: copertina + play/pause su **lock screen** e centro notifiche.
- Richiede capability "background audio" (iOS) e foreground service (Android).

### Note di revisione ⚠️
| # | Punto | Severità | Raccomandazione |
|---|-------|----------|-----------------|
| AU1 | **Banda free ≠ storage free** | 🔴 **Alto** | L'egress mensile dei piani free è limitato (pochi GB); lo streaming audio lo esaurisce con pochi utenti, NON "decine di migliaia". Valutare: CDN pubblica/Cloudflare R2 (egress gratuito), archive.org, bitrate basso (es. Opus 64 kbps), o download-and-cache locale. |
| AU2 | **Licenze dei contenuti** | 🔴 Alto | Tracce meditazione/musica/suoni devono essere **royalty-free / CC** con licenza compatibile. Documentare la fonte e la licenza di ogni traccia. Rischio legale se si usano contenuti protetti. |
| AU3 | **Offline & promessa local-first** | 🟠 Medio | Lo streaming richiede rete per *tutti* (anche ospiti), incrinando "funziona offline". Offrire **download per uso offline** delle tracce preferite (cache locale cifrata o filesystem app). |
| AU4 | **Catalogo locale può diventare stale** | 🟠 Medio | Se il JSON è solo locale, i nuovi brani non compaiono. Prevedere fetch del catalogo remoto **versionato** (ETag/`catalog_version`) con fallback alla copia locale. |
| AU5 | **`duration` come stringa** | 🟢 Basso | Salvare i secondi (int) per logica di player/progress; formattare in UI. |
| AU6 | **Claim sulle "frequenze" (gamma/binaurali)** | 🟢 Basso | Evitare affermazioni di efficacia medica non provate; descrizioni sobrie. |
