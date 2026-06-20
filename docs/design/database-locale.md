# Design — Database locale (local-first)

> Schema dati on-device per la modalità ospite (e cache locale in modalità account).
> Approccio **NoSQL embedded**: Hive (Flutter) oppure WatermelonDB / MMKV (React Native).
> _Stato: proposta del committente + note di revisione tecnica._

## Box logici

### 1. `user_profile` — configurazione
```json
{
  "user_id": "local_user_01",
  "onboarding_completed": true,
  "selected_goals": ["reduce_anxiety", "stop_procrastination"],
  "daily_streak": 5,
  "last_active_date": "2026-06-20",
  "notifications_enabled": true,
  "reminder_time": "21:30"
}
```

### 2. `mood_logs` — umore + diario (più check-in/giorno)
```json
{
  "log_id": "mood_1718875600",
  "timestamp": "2026-06-20T11:26:00Z",
  "mood_score": 2,                       // 1 (Pessimo) … 5 (Fantastico)
  "triggers": ["work", "lack_of_sleep"],
  "journal_note": "Oggi mi sento sopraffatto dalle scadenze. Non ho dormito bene.",
  "sentiment_analyzed": "anxious"        // calcolato localmente o dall'AI
}
```

### 3. `habit_tracker` — abitudini
```json
{
  "habit_id": "habit_01",
  "title": "Meditazione 5 min",
  "frequency": "daily",
  "created_at": "2026-06-15",
  "history": { "2026-06-16": true, "2026-06-17": true, "2026-06-18": false }
}
```

### 4. `chat_history` — memoria locale della chat
```json
{
  "session_id": "chat_session_2026_06_20",
  "messages": [
    { "sender": "user", "text": "Mi sento molto in ansia…", "timestamp": "2026-06-20T11:27:00Z" },
    { "sender": "ai",   "text": "È del tutto normale…",      "timestamp": "2026-06-20T11:27:05Z" }
  ]
}
```

---

## Note di revisione tecnica ⚠️

| # | Punto | Severità | Raccomandazione |
|---|-------|----------|-----------------|
| D1 | **Hive/MMKV NON sono cifrati di default** | 🔴 Alto | Il requisito AES-256 a riposo (NFR §6) non è soddisfatto da un box in chiaro. Usare `HiveAesCipher` (chiave 256-bit) con chiave in **secure storage** (`flutter_secure_storage` → iOS Keychain / Android Keystore). Per RN: MMKV con `encryptionKey`, o WatermelonDB su **SQLCipher**. |
| D2 | **`sentiment_analyzed` "dall'AI"** | 🟠 Medio | Se il sentiment è calcolato inviando il `journal_note` all'LLM esterno, si viola l'anonimizzazione (R2). Preferire sentiment **locale** (lessico/on-device); l'invio all'LLM resti confinato alla chat. |
| D3 | **ID basati su timestamp** (`mood_1718875600`) | 🟢 Basso | Due check-in nello stesso secondo collidono. Usare **UUID v4**. |
| D4 | **Manca il versioning dello schema** | 🟠 Medio | Aggiungere `schema_version` (a livello box o profilo) per gestire le **migrazioni** locali quando lo schema evolverà. |
| D5 | **`triggers` come stringhe libere** | 🟢 Basso | Definire un **vocabolario controllato** (enum) per trigger e `selected_goals`: le statistiche di Tab 4 richiedono valori coerenti per aggregare. |
| D6 | **NoSQL vs analytics (Tab 4)** | 🟢 Info | A scala *singolo utente* (migliaia di record max) caricare i `mood_logs` e aggregare in memoria è **perfettamente sostenibile**: NoSQL è una scelta pragmatica accettabile. Se le correlazioni diventeranno complesse, valutare SQLite. Decisione consapevole, non un errore. |
| D7 | **Sync ospite→account** | 🟠 Medio | Definire come migrare i box locali al primo login (id stabili, ultimo-scrittore-vince o merge). Vedi R4. |
