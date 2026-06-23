// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Open Well-Being';

  @override
  String get navHome => 'Home';

  @override
  String get navChat => 'Chat';

  @override
  String get navLibrary => 'Libreria';

  @override
  String get navProfile => 'Profilo';

  @override
  String get navStats => 'Statistiche';

  @override
  String get save => 'Salva';

  @override
  String get cancel => 'Annulla';

  @override
  String get continueLabel => 'Continua';

  @override
  String get close => 'Chiudi';

  @override
  String get settings => 'Impostazioni';

  @override
  String get privacy => 'Privacy';

  @override
  String appError(Object error) {
    return 'Errore: $error';
  }

  @override
  String placeholderContent(Object label) {
    return 'Contenuto: $label';
  }

  @override
  String get homeGreeting => 'Ciao 👋';

  @override
  String homeMoodToday(Object mood, Object time) {
    return 'Umore di oggi: $mood ($time)';
  }

  @override
  String get homeTipOfDay => 'Suggerimento del giorno';

  @override
  String contentMeta(Object category, Object minutes) {
    return '$category · $minutes min';
  }

  @override
  String tipMeta(Object title, Object minutes) {
    return '$title · $minutes min';
  }

  @override
  String get moodVeryBad => 'Pessimo';

  @override
  String get moodBad => 'No';

  @override
  String get moodNeutral => 'Neutro';

  @override
  String get moodGood => 'Buono';

  @override
  String get moodGreat => 'Fantastico';

  @override
  String get moodHowAreYou => 'Come ti senti?';

  @override
  String moodRecorded(Object mood) {
    return 'Umore registrato: $mood';
  }

  @override
  String get moodAddDetails => 'Aggiungi dettagli';

  @override
  String get moodDetails => 'Dettagli';

  @override
  String get moodTalkToLivie => 'Vuoi parlarne con Livie? 💬';

  @override
  String get detailsWhatInfluenced => 'Cosa ha influito?';

  @override
  String get detailsJournalOptional => 'Diario (opzionale)';

  @override
  String get habitCategoryMentalHealth => 'Salute mentale';

  @override
  String get habitCategoryBody => 'Corpo';

  @override
  String get habitCategoryProductivity => 'Produttività';

  @override
  String get habitCategoryRest => 'Riposo';

  @override
  String get dayMon => 'Lun';

  @override
  String get dayTue => 'Mar';

  @override
  String get dayWed => 'Mer';

  @override
  String get dayThu => 'Gio';

  @override
  String get dayFri => 'Ven';

  @override
  String get daySat => 'Sab';

  @override
  String get daySun => 'Dom';

  @override
  String get habitWhatToMake => 'Cosa vuoi far diventare un\'abitudine?';

  @override
  String get habitEveryDay => 'Tutti i giorni';

  @override
  String get habitChosenDays => 'Giorni scelti';

  @override
  String get habitReceiveReminder => 'Ricevi un promemoria';

  @override
  String habitReminderAt(Object time) {
    return 'Promemoria alle $time';
  }

  @override
  String get habitPermissionNeeded =>
      'Per i promemoria serve il permesso notifiche. Abilitalo dalle Impostazioni.';

  @override
  String get openSettings => 'Impostazioni';

  @override
  String get habitsYourHabits => 'Le tue abitudini';

  @override
  String get habitsTodo => 'Da fare';

  @override
  String get habitsDone => 'Completate';

  @override
  String habitsSectionCount(Object title, Object count) {
    return '$title · $count';
  }

  @override
  String get habitsAdd => 'Aggiungi abitudine';

  @override
  String get libArticles => 'Articoli';

  @override
  String get libSounds => 'Suoni';

  @override
  String get libAll => 'Tutti';

  @override
  String get readerDisclaimer =>
      'Contenuto educativo, non sostituisce un consiglio medico.';

  @override
  String get miniPlayerStop => 'Ferma';

  @override
  String get onbTagline => 'Un\'app per te, gratis al 100% e privata.';

  @override
  String get onbStart => 'Inizia';

  @override
  String get onbWhatToWorkOn => 'Su cosa vuoi lavorare?';

  @override
  String get onbSyncTitle => 'Vuoi sincronizzare?';

  @override
  String get onbSyncBody =>
      'Puoi creare un account più tardi. I tuoi dati restano sul telefono.';

  @override
  String get onbContinueGuest => 'Continua come ospite';

  @override
  String get onbGoalAnxiety => 'Ansia';

  @override
  String get onbGoalProcrastination => 'Procrastinazione';

  @override
  String get onbGoalSleep => 'Sonno';

  @override
  String get onbGoalProductivity => 'Produttività';

  @override
  String get onbGoalAwareness => 'Consapevolezza';

  @override
  String get statsWeek => 'Settimana';

  @override
  String get statsMonth => 'Mese';

  @override
  String get statsYear => 'Anno';

  @override
  String get statsProgress => 'Progressi';

  @override
  String get statsMoodTrend => 'Andamento dell\'umore';

  @override
  String get statsNoData => '— nessun dato nel periodo';

  @override
  String statsStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '1 giorno',
    );
    return 'Streak: $_temp0';
  }

  @override
  String get statsInsights => 'I tuoi insight';

  @override
  String get statsKeepLogging =>
      'Continua a registrare per scoprire le tue tendenze.';

  @override
  String get infoTitle => 'Info sul Progetto';

  @override
  String get infoTagline =>
      'Un\'app gratuita e open-source per il benessere mentale. I tuoi dati restano sul tuo dispositivo: nessun account obbligatorio, nessuna pubblicità, nessun tracciamento.';

  @override
  String get infoPrivacyHeading => 'Privacy';

  @override
  String get infoPrivacyBody =>
      'In modalità ospite i tuoi diari e umori non lasciano mai il telefono.';

  @override
  String get infoImportantHeading => 'Importante';

  @override
  String get infoImportantBody =>
      'Open Well-Being non è un servizio medico né un servizio di emergenza. In caso di crisi, contatta un professionista o i numeri di emergenza.';

  @override
  String get chatCrisis =>
      'Sembra che tu stia attraversando un momento molto difficile.';

  @override
  String get chatHint => 'Scrivi a Livie…';

  @override
  String get chatSend => 'Invia';

  @override
  String get chatTyping => 'Livie sta scrivendo…';

  @override
  String get settingsLoading => 'Caricamento…';

  @override
  String settingsGuestMode(Object count) {
    return 'Modalità: ospite · Obiettivi: $count';
  }

  @override
  String get settingsNotifications => 'Notifiche';

  @override
  String get settingsAiAssistant => 'Assistente AI';

  @override
  String get settingsAiOnDevice => 'On-device (consigliato)';

  @override
  String get settingsAiByoKey => 'Usa la mia chiave (BYO)';

  @override
  String get settingsByoWarning =>
      'I tuoi messaggi verranno inviati al provider cloud scelto — fuori dal tuo dispositivo.';

  @override
  String get settingsModelAbsent => 'Modello non scaricato';

  @override
  String settingsModelDownloading(Object pct) {
    return 'Download… $pct%';
  }

  @override
  String get settingsModelReady => 'Modello pronto';

  @override
  String get settingsDownloadModel => 'Scarica modello AI';

  @override
  String get settingsDownloadSize => '~2,6 GB · meglio in Wi-Fi';

  @override
  String get settingsInfoProject => 'Info sul Progetto';

  @override
  String get settingsExport => 'Esporta i miei dati';

  @override
  String get settingsExported => 'Dati esportati';

  @override
  String get settingsExportError => 'Errore durante l\'esportazione';

  @override
  String get settingsDeleteAll => 'Cancella tutti i dati';

  @override
  String get settingsDeleteConfirmBody =>
      'Questa operazione elimina in modo permanente tutti i tuoi dati. Non è possibile annullare.';

  @override
  String get settingsDelete => 'Elimina';

  @override
  String get settingsDeleted => 'Tutti i dati sono stati eliminati';
}
