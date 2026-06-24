import '../../l10n/app_localizations.dart';

/// Fattori d'influenza dell'umore. L'ordine = ordine di visualizzazione.
enum TriggerTag {
  work,
  family,
  study,
  friends,
  relationship,
  health,
  lackOfSleep,
  freeTime,
  finances,
  weather,
}

/// Etichetta localizzata di un fattore (trigger) dell'umore.
String triggerTagLabel(AppLocalizations l10n, TriggerTag t) => switch (t) {
      TriggerTag.work => l10n.trigWork,
      TriggerTag.family => l10n.trigFamily,
      TriggerTag.study => l10n.trigStudy,
      TriggerTag.friends => l10n.trigFriends,
      TriggerTag.relationship => l10n.trigRelationship,
      TriggerTag.health => l10n.trigHealth,
      TriggerTag.lackOfSleep => l10n.trigLackOfSleep,
      TriggerTag.freeTime => l10n.trigFreeTime,
      TriggerTag.finances => l10n.trigFinances,
      TriggerTag.weather => l10n.trigWeather,
    };

/// Parsing tollerante: un nome non più presente (dati di versioni precedenti)
/// viene ignorato invece di far fallire la deserializzazione.
TriggerTag? triggerTagFromName(String name) {
  for (final t in TriggerTag.values) {
    if (t.name == name) return t;
  }
  return null;
}
