import '../../l10n/app_localizations.dart';

enum TriggerTag { work, family, relationships, sleep, health, finances, exercise, social }

/// Etichetta localizzata di un fattore (trigger) dell'umore.
String triggerTagLabel(AppLocalizations l10n, TriggerTag t) => switch (t) {
      TriggerTag.work => l10n.trigWork,
      TriggerTag.family => l10n.trigFamily,
      TriggerTag.relationships => l10n.trigRelationships,
      TriggerTag.sleep => l10n.trigSleep,
      TriggerTag.health => l10n.trigHealth,
      TriggerTag.finances => l10n.trigFinances,
      TriggerTag.exercise => l10n.trigExercise,
      TriggerTag.social => l10n.trigSocial,
    };
