/// Obiettivi di benessere scelti in onboarding. L'ordine = ordine nella griglia.
enum Goal { reduceAnxiety, betterSleep, productivity, selfEsteem, stress, relationships }

/// Parsing tollerante: un obiettivo non più presente (dati di versioni
/// precedenti, es. `mindfulness`/`stopProcrastination`) viene ignorato invece
/// di far fallire la deserializzazione.
Goal? goalFromName(String name) {
  for (final g in Goal.values) {
    if (g.name == name) return g;
  }
  return null;
}
