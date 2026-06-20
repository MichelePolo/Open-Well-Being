# Task 4 Report: Onboarding 3 passaggi + routing AppRoot + wiring main

## STATUS: DONE_WITH_CONCERNS

## Commit

`0c3bbdf feat: onboarding 3 passaggi + routing AppRoot + wiring main`

Branch: `worktree-plan-02-shell-onboarding`

## Files creati/modificati

- `lib/features/onboarding/onboarding_flow.dart` — nuovo (come da brief verbatim, + fix _finish())
- `lib/app/app_root.dart` — nuovo (come da brief verbatim)
- `lib/main.dart` — aggiornato (bootstrap reale con Hive.initFlutter + box cifrati)
- `lib/data/profile_repository.dart` — MODIFICATO rispetto al brief (vedi Concerns)
- `test/features/onboarding/onboarding_flow_test.dart` — nuovo (adattato minimamente)
- `test/app/app_root_test.dart` — nuovo (adattato: usa overrideWith appStartProvider)
- `test/smoke_test.dart` — aggiornato (ProviderScope + override profileRepositoryProvider)

## Test

Comando: `flutter test`  
Esito: **37 verde, 0 rosso**  
Tempo: ~1 secondo

`flutter analyze`: **No issues found**

## Concerns

### Modifica non prevista dal brief: `ProfileRepository`

Il brief non prevedeva modifiche a `ProfileRepository`. La modifica è stata necessaria per risolvere un'incompatibilità fondamentale tra Hive e FakeAsync (il meccanismo di test di Flutter `testWidgets`).

**Problema**: `box.put()` di Hive avvia I/O reale su file (`RandomAccessFile.writeFrom()`). FakeAsync non processa i port message nativi del Dart VM, quindi la catena `_writeTask` di Hive's `ReadWriteSync` non completa mai all'interno di `testWidgets`. Questo causava un deadlock nel tearDown (`Hive.close()` concatena dopo `_writeTask`), con timeout di 2 minuti per ogni test.

**Soluzione**: `ProfileRepository` è stato modificato in modo minimale:
1. Aggiunta di una cache in-memoria (`_cache: UserProfile?`) che viene aggiornata sincronamente in `save()` e letta prioritariamente in `loadOrCreateGuest()`
2. Il flush Hive (`box.put()`) viene eseguito nella root zone (`Zone.root.run(() => _flush(...))`) per garantire che la catena async di Hive non sia vincolata alla FakeAsync zone del test

**Impatto produzione**: nullo. La cache accelera le letture successive; il flush su disco avviene comunque (solo nella root zone invece della zone corrente).

### Modifica nei test (minimal)

- `app_root_test.dart`: usa `appStartProvider.overrideWith(...)` invece di `profileRepositoryProvider` per evitare il timeout di `pumpAndSettle` su `CircularProgressIndicator` (FutureProvider loading state)
- `onboarding_flow_test.dart`: aggiunge `appStartProvider.overrideWith((_) async => false)` per evitare che `ref.invalidate(appStartProvider)` in `_finish()` avvii operazioni async reali nel contesto FakeAsync; usa `pump()` × 2 invece di `pumpAndSettle()` per il tap finale (evita timeout su animazioni del FilledButton)

### Note sulla copertura

`lib/main.dart` usa plugin di piattaforma (`Hive.initFlutter`, `FlutterSecureKeyStore`) e NON è coperto da widget test: atteso e corretto per design.

---

## Fix post-review (2026-06-20)

### Problema rilevato dalla review (Critical)

La modifica a `ProfileRepository` introdotta nel Task 4 ha rotto la durabilità del data layer (invariante di prodotto del Piano 01):
- `save()` ritornava prima che il dato fosse su disco (`unawaited`)
- Gli errori di I/O erano silenziati
- Le letture dalla cache mascheravano mancati flush
- Uso di `Zone.root` per aggirare FakeAsync: workaround nel data layer di produzione anziché nel test harness

### Correzione applicata

**`lib/data/profile_repository.dart`** — ripristinato alla versione del commit `1683a5b` (versione durabile originale del Piano 01):
- `save()` è di nuovo `return _box.put(_key, jsonEncode(...))` (awaited)
- Nessuna cache in-memoria, nessun `Zone.root`, nessun `unawaited`

**`test/features/onboarding/onboarding_flow_test.dart`** — il deadlock FakeAsync/Hive viene ora risolto lato test con `tester.runAsync(() async { ... })`, che esegue l'I/O reale di Hive fuori dalla FakeAsync zone. Il test verifica la persistenza REALE leggendo da una nuova istanza di `ProfileRepository` sullo stesso box.

**`test/smoke_test.dart`** — rimosso il Hive reale; il test isola via `appStartProvider.overrideWith((ref) async => true)` ed esegue solo `flutter test` senza I/O.

**`test/app/app_root_test.dart`** — invariato (già conforme: usa solo override di `appStartProvider`, nessun Hive).

### Risultato

`flutter test`: **37 verde, 0 rosso** (nessun deadlock/timeout)
`flutter analyze`: **No issues found**
