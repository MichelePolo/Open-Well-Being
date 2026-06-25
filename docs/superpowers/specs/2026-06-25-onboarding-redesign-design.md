# Design — Onboarding v2 (3 fasi, fedele al prototipo)

_2026-06-25 · approvato in brainstorming_

## Obiettivo
Sostituire **interamente** l'onboarding attuale (Benvenuto → Consenso → wizard dettagliato →
Obiettivi) con il wizard a **3 fasi** del prototipo allegato, rispettandone contenuti, grafica e
tipografia. "Procedi in locale (Ospite)" porta alla Home attuale.

## Decisioni (dal brainstorming)
- **Solo nome** raccolto in onboarding (Fase 1). Cognome/data/pronome/occupazione **restano**
  in Impostazioni › Profilo (`PersonalInfoForm`/`ProfilePage` invariati). Eliza usa subito il nome.
- **Google/Apple**: nessun login/sync reale → tap mostra snackbar "Sincronizzazione non ancora
  disponibile". Solo "Procedi in locale" completa l'onboarding.
- **Tipografia**: **Poppins** inclusa come asset TTF (offline-first), `fontFamily` globale.
- **Icone**: Material (`language`, `person`) — niente loghi brand per ora.
- Lo step di **consenso esplicito** sparisce: la privacy è la card informativa di Fase 1.
- "browser" del prototipo → "questo dispositivo" (app nativa).

## Le 3 fasi
1. **Fase 1** — tile logo (cuore) + "Open Well-Being" + "PROJECT OPEN WELL-BEING"; titolo
   *"Il benessere mentale, per tutti."*; paragrafo di benvenuto; card *"Trasparenza e Privacy al
   100%"*; campo *"Come possiamo chiamarti?"* (nome); CTA gradiente *"Iniziamo l'esplorazione"*.
2. **Fase 2** — *"Quali sono i tuoi obiettivi di benessere?"* + sottotitolo; griglia **2×3** dei 6
   obiettivi con spunta sui selezionati; *Indietro* / *Continua*.
3. **Fase 3** — *"Sincronizzazione Account (Opzionale)"* + sottotitolo; *Sincronizza con Google* /
   *Sincronizza con Apple* (snackbar); nota "Nessun obbligo…"; *Indietro* / **"Procedi in locale
   (Ospite)"** → `_finish` → Home.

## Architettura
- `OnboardingFlow` (ConsumerStatefulWidget) con `_step` 0..2 e stato `_name`, `_selected`.
- Componenti condivisi: `_OnboardingScaffold` (sfondo gradiente + card + `_StepHeader` con barra a
  3 segmenti e "Fase X di 3"); `_GradientButton` (gradiente arancio→rosso, testo bianco bold).
- `_finish`: `profile.copyWith(onboardingCompleted: true, selectedGoals, ...)` +
  `withPersonalData`/`copyWith(firstName)` → `repo.save` → `ref.invalidate(appStartProvider)`.

## Modello dati
- `Goal` enum → 6 valori: `reduceAnxiety, betterSleep, productivity, selfEsteem, stress,
  relationships`. (Rimossi `stopProcrastination`, `mindfulness`.)
- `UserProfile.fromJson`: parsing obiettivi **tollerante** (`goalFromName`, valore legacy ignorato).
- Salvato in onboarding: `firstName`, `selectedGoals`, `onboardingCompleted`.

## Tema / tipografia
- `assets/fonts/Poppins/*.ttf` (Regular/Medium/SemiBold/Bold, OFL) dichiarati in `pubspec.yaml`.
- `buildAppTheme`: `fontFamily: 'Poppins'`. Nuovi colori gradiente CTA in `AppColors`
  (`ctaStart`/`ctaEnd`). Etichette maiuscole spaziate, titoli bold come da prototipo.

## i18n
Chiavi ARB IT/EN nuove/aggiornate: titolo+body benvenuto, project tag, card privacy (titolo+body),
label nome, CTA esplora, "Fase {n} di 3", titolo+sottotitolo obiettivi, 6 etichette obiettivi,
Indietro, titolo+sottotitolo+nota sync, label Google/Apple, "Procedi in locale", snackbar sync.

## Test
- `Goal`: round-trip JSON + retro-compat (obiettivo legacy → ignorato).
- Onboarding: Fase1 inserisce nome → Fase2 seleziona obiettivo → Fase3 "Procedi in locale" →
  profilo persiste (`onboardingCompleted`, `firstName`, `selectedGoals`) e si arriva alla Home;
  Google → snackbar; *Indietro* naviga tra le fasi.
- Aggiornare i test onboarding esistenti al nuovo flusso. Suite verde, `flutter analyze` pulito.

## Fuori scope
Login/sync cloud reale (solo placeholder); loghi brand Google/Apple; modifica obiettivi runtime
fuori dall'onboarding.
