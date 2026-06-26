import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it')
  ];

  /// Titolo dell'applicazione
  ///
  /// In it, this message translates to:
  /// **'Eliza'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In it, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navChat.
  ///
  /// In it, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// No description provided for @navLibrary.
  ///
  /// In it, this message translates to:
  /// **'Libreria'**
  String get navLibrary;

  /// No description provided for @navProfile.
  ///
  /// In it, this message translates to:
  /// **'Profilo'**
  String get navProfile;

  /// No description provided for @navStats.
  ///
  /// In it, this message translates to:
  /// **'Statistiche'**
  String get navStats;

  /// No description provided for @save.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get cancel;

  /// No description provided for @continueLabel.
  ///
  /// In it, this message translates to:
  /// **'Continua'**
  String get continueLabel;

  /// No description provided for @close.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get close;

  /// No description provided for @settings.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get settings;

  /// No description provided for @privacy.
  ///
  /// In it, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @appError.
  ///
  /// In it, this message translates to:
  /// **'Errore: {error}'**
  String appError(Object error);

  /// No description provided for @placeholderContent.
  ///
  /// In it, this message translates to:
  /// **'Contenuto: {label}'**
  String placeholderContent(Object label);

  /// No description provided for @homeGreeting.
  ///
  /// In it, this message translates to:
  /// **'Ciao 👋'**
  String get homeGreeting;

  /// No description provided for @homeMoodToday.
  ///
  /// In it, this message translates to:
  /// **'Umore di oggi: {mood} ({time})'**
  String homeMoodToday(Object mood, Object time);

  /// No description provided for @homeTipOfDay.
  ///
  /// In it, this message translates to:
  /// **'Suggerimento del Giorno'**
  String get homeTipOfDay;

  /// No description provided for @contentMeta.
  ///
  /// In it, this message translates to:
  /// **'{category} · {minutes} min'**
  String contentMeta(Object category, Object minutes);

  /// No description provided for @tipMeta.
  ///
  /// In it, this message translates to:
  /// **'{title} · {minutes} min'**
  String tipMeta(Object title, Object minutes);

  /// No description provided for @moodVeryBad.
  ///
  /// In it, this message translates to:
  /// **'Teso'**
  String get moodVeryBad;

  /// No description provided for @moodBad.
  ///
  /// In it, this message translates to:
  /// **'Stanco'**
  String get moodBad;

  /// No description provided for @moodNeutral.
  ///
  /// In it, this message translates to:
  /// **'Neutro'**
  String get moodNeutral;

  /// No description provided for @moodGood.
  ///
  /// In it, this message translates to:
  /// **'Sereno'**
  String get moodGood;

  /// No description provided for @moodGreat.
  ///
  /// In it, this message translates to:
  /// **'Felice'**
  String get moodGreat;

  /// No description provided for @moodHowAreYou.
  ///
  /// In it, this message translates to:
  /// **'Come ti senti?'**
  String get moodHowAreYou;

  /// No description provided for @moodRecorded.
  ///
  /// In it, this message translates to:
  /// **'Umore registrato: {mood}'**
  String moodRecorded(Object mood);

  /// No description provided for @moodAddDetails.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi dettagli'**
  String get moodAddDetails;

  /// No description provided for @moodDetails.
  ///
  /// In it, this message translates to:
  /// **'Dettagli'**
  String get moodDetails;

  /// No description provided for @moodTalkToEliza.
  ///
  /// In it, this message translates to:
  /// **'Vuoi parlarne con Eliza? 💬'**
  String get moodTalkToEliza;

  /// No description provided for @detailsWhatInfluenced.
  ///
  /// In it, this message translates to:
  /// **'Cosa ha influito?'**
  String get detailsWhatInfluenced;

  /// No description provided for @detailsJournalOptional.
  ///
  /// In it, this message translates to:
  /// **'Diario (opzionale)'**
  String get detailsJournalOptional;

  /// No description provided for @habitCategoryMentalHealth.
  ///
  /// In it, this message translates to:
  /// **'Salute mentale'**
  String get habitCategoryMentalHealth;

  /// No description provided for @habitCategoryBody.
  ///
  /// In it, this message translates to:
  /// **'Corpo'**
  String get habitCategoryBody;

  /// No description provided for @habitCategoryProductivity.
  ///
  /// In it, this message translates to:
  /// **'Produttività'**
  String get habitCategoryProductivity;

  /// No description provided for @habitCategoryRest.
  ///
  /// In it, this message translates to:
  /// **'Riposo'**
  String get habitCategoryRest;

  /// No description provided for @dayMon.
  ///
  /// In it, this message translates to:
  /// **'Lun'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In it, this message translates to:
  /// **'Mar'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In it, this message translates to:
  /// **'Mer'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In it, this message translates to:
  /// **'Gio'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In it, this message translates to:
  /// **'Ven'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In it, this message translates to:
  /// **'Sab'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In it, this message translates to:
  /// **'Dom'**
  String get daySun;

  /// No description provided for @habitWhatToMake.
  ///
  /// In it, this message translates to:
  /// **'Cosa vuoi far diventare un\'abitudine?'**
  String get habitWhatToMake;

  /// No description provided for @habitEveryDay.
  ///
  /// In it, this message translates to:
  /// **'Tutti i giorni'**
  String get habitEveryDay;

  /// No description provided for @habitChosenDays.
  ///
  /// In it, this message translates to:
  /// **'Giorni scelti'**
  String get habitChosenDays;

  /// No description provided for @habitReceiveReminder.
  ///
  /// In it, this message translates to:
  /// **'Ricevi un promemoria'**
  String get habitReceiveReminder;

  /// No description provided for @habitReminderAt.
  ///
  /// In it, this message translates to:
  /// **'Promemoria alle {time}'**
  String habitReminderAt(Object time);

  /// No description provided for @habitPermissionNeeded.
  ///
  /// In it, this message translates to:
  /// **'Per i promemoria serve il permesso notifiche. Abilitalo dalle Impostazioni.'**
  String get habitPermissionNeeded;

  /// No description provided for @openSettings.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get openSettings;

  /// No description provided for @habitsYourHabits.
  ///
  /// In it, this message translates to:
  /// **'Le tue abitudini'**
  String get habitsYourHabits;

  /// No description provided for @habitsTodo.
  ///
  /// In it, this message translates to:
  /// **'Da fare'**
  String get habitsTodo;

  /// No description provided for @habitsDone.
  ///
  /// In it, this message translates to:
  /// **'Completate'**
  String get habitsDone;

  /// No description provided for @habitsSectionCount.
  ///
  /// In it, this message translates to:
  /// **'{title} · {count}'**
  String habitsSectionCount(Object title, Object count);

  /// No description provided for @habitsAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi abitudine'**
  String get habitsAdd;

  /// No description provided for @libArticles.
  ///
  /// In it, this message translates to:
  /// **'Articoli'**
  String get libArticles;

  /// No description provided for @libSounds.
  ///
  /// In it, this message translates to:
  /// **'Suoni'**
  String get libSounds;

  /// No description provided for @libAll.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get libAll;

  /// No description provided for @readerDisclaimer.
  ///
  /// In it, this message translates to:
  /// **'Contenuto educativo, non sostituisce un consiglio medico.'**
  String get readerDisclaimer;

  /// No description provided for @miniPlayerStop.
  ///
  /// In it, this message translates to:
  /// **'Ferma'**
  String get miniPlayerStop;

  /// No description provided for @a11yPlay.
  ///
  /// In it, this message translates to:
  /// **'Riproduci'**
  String get a11yPlay;

  /// No description provided for @a11yPause.
  ///
  /// In it, this message translates to:
  /// **'Pausa'**
  String get a11yPause;

  /// No description provided for @onbTagline.
  ///
  /// In it, this message translates to:
  /// **'Un\'app per te, gratis al 100% e privata.'**
  String get onbTagline;

  /// No description provided for @onbStart.
  ///
  /// In it, this message translates to:
  /// **'Inizia'**
  String get onbStart;

  /// No description provided for @onbWhatToWorkOn.
  ///
  /// In it, this message translates to:
  /// **'Su cosa vuoi lavorare?'**
  String get onbWhatToWorkOn;

  /// No description provided for @onbSyncTitle.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione Account (Opzionale)'**
  String get onbSyncTitle;

  /// No description provided for @onbSyncBody.
  ///
  /// In it, this message translates to:
  /// **'Puoi creare un account più tardi. I tuoi dati restano sul telefono.'**
  String get onbSyncBody;

  /// No description provided for @onbContinueGuest.
  ///
  /// In it, this message translates to:
  /// **'Continua come ospite'**
  String get onbContinueGuest;

  /// No description provided for @onbGoalAnxiety.
  ///
  /// In it, this message translates to:
  /// **'Ridurre l\'Ansia'**
  String get onbGoalAnxiety;

  /// No description provided for @onbGoalProcrastination.
  ///
  /// In it, this message translates to:
  /// **'Procrastinazione'**
  String get onbGoalProcrastination;

  /// No description provided for @onbGoalSleep.
  ///
  /// In it, this message translates to:
  /// **'Migliorare il Sonno'**
  String get onbGoalSleep;

  /// No description provided for @onbGoalProductivity.
  ///
  /// In it, this message translates to:
  /// **'Aumentare la Produttività'**
  String get onbGoalProductivity;

  /// No description provided for @onbGoalAwareness.
  ///
  /// In it, this message translates to:
  /// **'Consapevolezza'**
  String get onbGoalAwareness;

  /// No description provided for @statsWeek.
  ///
  /// In it, this message translates to:
  /// **'Settimana'**
  String get statsWeek;

  /// No description provided for @statsMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese'**
  String get statsMonth;

  /// No description provided for @statsYear.
  ///
  /// In it, this message translates to:
  /// **'Anno'**
  String get statsYear;

  /// No description provided for @statsProgress.
  ///
  /// In it, this message translates to:
  /// **'Progressi'**
  String get statsProgress;

  /// No description provided for @statsMoodTrend.
  ///
  /// In it, this message translates to:
  /// **'Andamento dell\'umore'**
  String get statsMoodTrend;

  /// No description provided for @statsNoData.
  ///
  /// In it, this message translates to:
  /// **'— nessun dato nel periodo'**
  String get statsNoData;

  /// No description provided for @statsStreak.
  ///
  /// In it, this message translates to:
  /// **'Streak: {days, plural, =1{1 giorno} other{{days} giorni}}'**
  String statsStreak(int days);

  /// No description provided for @statsInsights.
  ///
  /// In it, this message translates to:
  /// **'I tuoi insight'**
  String get statsInsights;

  /// No description provided for @statsKeepLogging.
  ///
  /// In it, this message translates to:
  /// **'Continua a registrare per scoprire le tue tendenze.'**
  String get statsKeepLogging;

  /// No description provided for @infoTitle.
  ///
  /// In it, this message translates to:
  /// **'Info sul Progetto'**
  String get infoTitle;

  /// No description provided for @infoTagline.
  ///
  /// In it, this message translates to:
  /// **'Un\'app gratuita e open-source per il benessere mentale. I tuoi dati restano sul tuo dispositivo: nessun account obbligatorio, nessuna pubblicità, nessun tracciamento.'**
  String get infoTagline;

  /// No description provided for @infoPrivacyHeading.
  ///
  /// In it, this message translates to:
  /// **'Privacy'**
  String get infoPrivacyHeading;

  /// No description provided for @infoPrivacyBody.
  ///
  /// In it, this message translates to:
  /// **'In modalità ospite i tuoi diari e umori non lasciano mai il telefono.'**
  String get infoPrivacyBody;

  /// No description provided for @infoImportantHeading.
  ///
  /// In it, this message translates to:
  /// **'Importante'**
  String get infoImportantHeading;

  /// No description provided for @infoImportantBody.
  ///
  /// In it, this message translates to:
  /// **'Open Well-Being non è un servizio medico né un servizio di emergenza. In caso di crisi, contatta un professionista o i numeri di emergenza.'**
  String get infoImportantBody;

  /// No description provided for @chatCrisis.
  ///
  /// In it, this message translates to:
  /// **'Sembra che tu stia attraversando un momento molto difficile.'**
  String get chatCrisis;

  /// No description provided for @chatHint.
  ///
  /// In it, this message translates to:
  /// **'Scrivi a Eliza…'**
  String get chatHint;

  /// No description provided for @chatSend.
  ///
  /// In it, this message translates to:
  /// **'Invia'**
  String get chatSend;

  /// No description provided for @chatTyping.
  ///
  /// In it, this message translates to:
  /// **'Eliza sta scrivendo…'**
  String get chatTyping;

  /// No description provided for @settingsLoading.
  ///
  /// In it, this message translates to:
  /// **'Caricamento…'**
  String get settingsLoading;

  /// No description provided for @settingsGuestMode.
  ///
  /// In it, this message translates to:
  /// **'Modalità: ospite · Obiettivi: {count}'**
  String settingsGuestMode(Object count);

  /// No description provided for @settingsNotifications.
  ///
  /// In it, this message translates to:
  /// **'Notifiche'**
  String get settingsNotifications;

  /// No description provided for @settingsAiAssistant.
  ///
  /// In it, this message translates to:
  /// **'Assistente AI'**
  String get settingsAiAssistant;

  /// No description provided for @settingsAiOnDevice.
  ///
  /// In it, this message translates to:
  /// **'On-device (consigliato)'**
  String get settingsAiOnDevice;

  /// No description provided for @settingsAiByoKey.
  ///
  /// In it, this message translates to:
  /// **'Usa la mia chiave (BYO)'**
  String get settingsAiByoKey;

  /// No description provided for @settingsByoWarning.
  ///
  /// In it, this message translates to:
  /// **'I tuoi messaggi verranno inviati al provider cloud scelto — fuori dal tuo dispositivo.'**
  String get settingsByoWarning;

  /// No description provided for @settingsModelAbsent.
  ///
  /// In it, this message translates to:
  /// **'Modello non scaricato'**
  String get settingsModelAbsent;

  /// No description provided for @settingsModelDownloading.
  ///
  /// In it, this message translates to:
  /// **'Download… {pct}%'**
  String settingsModelDownloading(Object pct);

  /// No description provided for @settingsModelReady.
  ///
  /// In it, this message translates to:
  /// **'Modello pronto'**
  String get settingsModelReady;

  /// No description provided for @settingsDownloadModel.
  ///
  /// In it, this message translates to:
  /// **'Scarica modello AI'**
  String get settingsDownloadModel;

  /// No description provided for @settingsDownloadSize.
  ///
  /// In it, this message translates to:
  /// **'~2,6 GB · meglio in Wi-Fi'**
  String get settingsDownloadSize;

  /// No description provided for @settingsInfoProject.
  ///
  /// In it, this message translates to:
  /// **'Info sul Progetto'**
  String get settingsInfoProject;

  /// No description provided for @settingsExport.
  ///
  /// In it, this message translates to:
  /// **'Esporta i miei dati'**
  String get settingsExport;

  /// No description provided for @settingsExported.
  ///
  /// In it, this message translates to:
  /// **'Dati esportati'**
  String get settingsExported;

  /// No description provided for @settingsExportError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante l\'esportazione'**
  String get settingsExportError;

  /// No description provided for @settingsDeleteAll.
  ///
  /// In it, this message translates to:
  /// **'Cancella tutti i dati'**
  String get settingsDeleteAll;

  /// No description provided for @settingsDeleteConfirmBody.
  ///
  /// In it, this message translates to:
  /// **'Questa operazione elimina in modo permanente tutti i tuoi dati. Non è possibile annullare.'**
  String get settingsDeleteConfirmBody;

  /// No description provided for @settingsDelete.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get settingsDelete;

  /// No description provided for @settingsDeleted.
  ///
  /// In it, this message translates to:
  /// **'Tutti i dati sono stati eliminati'**
  String get settingsDeleted;

  /// No description provided for @learnCatAnxiety.
  ///
  /// In it, this message translates to:
  /// **'Ansia'**
  String get learnCatAnxiety;

  /// No description provided for @learnCatProductivity.
  ///
  /// In it, this message translates to:
  /// **'Produttività'**
  String get learnCatProductivity;

  /// No description provided for @learnCatSleep.
  ///
  /// In it, this message translates to:
  /// **'Sonno'**
  String get learnCatSleep;

  /// No description provided for @learnCatMindfulness.
  ///
  /// In it, this message translates to:
  /// **'Consapevolezza'**
  String get learnCatMindfulness;

  /// No description provided for @soundCatSleep.
  ///
  /// In it, this message translates to:
  /// **'Sonno'**
  String get soundCatSleep;

  /// No description provided for @soundCatFocus.
  ///
  /// In it, this message translates to:
  /// **'Focus'**
  String get soundCatFocus;

  /// No description provided for @soundCatMeditation.
  ///
  /// In it, this message translates to:
  /// **'Meditazione'**
  String get soundCatMeditation;

  /// No description provided for @trigWork.
  ///
  /// In it, this message translates to:
  /// **'Lavoro'**
  String get trigWork;

  /// No description provided for @trigFamily.
  ///
  /// In it, this message translates to:
  /// **'Famiglia'**
  String get trigFamily;

  /// No description provided for @trigStudy.
  ///
  /// In it, this message translates to:
  /// **'Studio / Università'**
  String get trigStudy;

  /// No description provided for @trigFriends.
  ///
  /// In it, this message translates to:
  /// **'Amici'**
  String get trigFriends;

  /// No description provided for @trigRelationship.
  ///
  /// In it, this message translates to:
  /// **'Relazione di Coppia'**
  String get trigRelationship;

  /// No description provided for @trigHealth.
  ///
  /// In it, this message translates to:
  /// **'Salute'**
  String get trigHealth;

  /// No description provided for @trigLackOfSleep.
  ///
  /// In it, this message translates to:
  /// **'Mancanza di Sonno'**
  String get trigLackOfSleep;

  /// No description provided for @trigFreeTime.
  ///
  /// In it, this message translates to:
  /// **'Tempo Libero'**
  String get trigFreeTime;

  /// No description provided for @trigFinances.
  ///
  /// In it, this message translates to:
  /// **'Finanze'**
  String get trigFinances;

  /// No description provided for @trigWeather.
  ///
  /// In it, this message translates to:
  /// **'Tempo Atmosferico'**
  String get trigWeather;

  /// No description provided for @insightHabitMood.
  ///
  /// In it, this message translates to:
  /// **'Nei giorni in cui completi «{habit}», il tuo umore medio è più alto.'**
  String insightHabitMood(Object habit);

  /// No description provided for @insightTriggerMood.
  ///
  /// In it, this message translates to:
  /// **'Quando tra i fattori c\'è «{trigger}», il tuo umore medio tende a essere più basso.'**
  String insightTriggerMood(Object trigger);

  /// No description provided for @emergencyDisclaimer.
  ///
  /// In it, this message translates to:
  /// **'Non sono un servizio di emergenza né un sostituto di un medico. Se stai pensando di farti del male, contatta subito qualcuno che può aiutarti.'**
  String get emergencyDisclaimer;

  /// No description provided for @emCall.
  ///
  /// In it, this message translates to:
  /// **'Chiama'**
  String get emCall;

  /// No description provided for @emName112.
  ///
  /// In it, this message translates to:
  /// **'Emergenza (UE)'**
  String get emName112;

  /// No description provided for @emDesc112.
  ///
  /// In it, this message translates to:
  /// **'Numero unico di emergenza.'**
  String get emDesc112;

  /// No description provided for @emDescTelefonoAmico.
  ///
  /// In it, this message translates to:
  /// **'Ascolto per chi si sente solo o in difficoltà.'**
  String get emDescTelefonoAmico;

  /// No description provided for @emDescSamaritans.
  ///
  /// In it, this message translates to:
  /// **'Supporto per chi è in crisi.'**
  String get emDescSamaritans;

  /// No description provided for @emDescAzzurro.
  ///
  /// In it, this message translates to:
  /// **'Ascolto e aiuto per bambini e adolescenti.'**
  String get emDescAzzurro;

  /// No description provided for @privTitle.
  ///
  /// In it, this message translates to:
  /// **'Informativa sulla privacy'**
  String get privTitle;

  /// No description provided for @privUpdated.
  ///
  /// In it, this message translates to:
  /// **'Ultimo aggiornamento: 2026-06-23 · bozza pre-rilascio'**
  String get privUpdated;

  /// No description provided for @privInBriefH.
  ///
  /// In it, this message translates to:
  /// **'In breve'**
  String get privInBriefH;

  /// No description provided for @privInBriefB.
  ///
  /// In it, this message translates to:
  /// **'Open Well-Being è un\'app local-first: i tuoi dati (umore, diario, abitudini, profilo, conversazioni con l\'assistente) restano sul tuo dispositivo. Nessun account obbligatorio, nessuna pubblicità, nessun tracciamento. L\'assistente AI funziona interamente sul dispositivo.'**
  String get privInBriefB;

  /// No description provided for @privDataH.
  ///
  /// In it, this message translates to:
  /// **'Quali dati e dove'**
  String get privDataH;

  /// No description provided for @privDataB.
  ///
  /// In it, this message translates to:
  /// **'Umore e check-in, abitudini, profilo e le conversazioni con \"Eliza\" sono salvati localmente in un archivio cifrato (AES-256). Il profilo può includere alcuni dati che fornisci in modo facoltativo (nome, cognome, data di nascita, pronome, occupazione): restano solo sul tuo dispositivo, servono a personalizzare l\'assistente e non vengono mai inviati a un server. Non raccogliamo posizione, identificativi pubblicitari né dati analitici d\'uso.'**
  String get privDataB;

  /// No description provided for @privNetH.
  ///
  /// In it, this message translates to:
  /// **'Rete'**
  String get privNetH;

  /// No description provided for @privNetB.
  ///
  /// In it, this message translates to:
  /// **'L\'app funziona offline. Le uniche interazioni di rete sono: il download una tantum del modello AI da Hugging Face (un fornitore terzo, che può registrare dati tecnici come l\'IP secondo la sua informativa; nessun tuo dato personale è incluso) e l\'apertura del dialer per chiamare i numeri di emergenza. L\'inferenza dell\'assistente avviene in locale.'**
  String get privNetB;

  /// No description provided for @privNoSaleH.
  ///
  /// In it, this message translates to:
  /// **'Niente profilazione, pubblicità o vendita'**
  String get privNoSaleH;

  /// No description provided for @privNoSaleB.
  ///
  /// In it, this message translates to:
  /// **'Non profiliamo a fini pubblicitari, non mostriamo annunci e non vendiamo né condividiamo i tuoi dati con terzi.'**
  String get privNoSaleB;

  /// No description provided for @privControlsH.
  ///
  /// In it, this message translates to:
  /// **'I tuoi controlli'**
  String get privControlsH;

  /// No description provided for @privControlsB.
  ///
  /// In it, this message translates to:
  /// **'Puoi esportare i tuoi dati e cancellarli del tutto (\"Cancella tutti i dati\") dalle Impostazioni. Disinstallando l\'app, i dati locali vengono rimossi.'**
  String get privControlsB;

  /// No description provided for @privSecurityH.
  ///
  /// In it, this message translates to:
  /// **'Sicurezza'**
  String get privSecurityH;

  /// No description provided for @privSecurityB.
  ///
  /// In it, this message translates to:
  /// **'I dati locali sono cifrati a riposo (AES-256); la chiave è custodita nello storage sicuro del sistema. La protezione del dispositivo (blocco schermo, aggiornamenti) contribuisce alla sicurezza complessiva.'**
  String get privSecurityB;

  /// No description provided for @privMinorsH.
  ///
  /// In it, this message translates to:
  /// **'Minori e contatti'**
  String get privMinorsH;

  /// No description provided for @privMinorsB.
  ///
  /// In it, this message translates to:
  /// **'L\'app può chiederti facoltativamente alcuni dati anagrafici (es. nome, data di nascita), che restano sul dispositivo; nessun campo è obbligatorio. Non è destinata alla raccolta di dati da minori. Per domande sulla privacy, usa il contatto indicato nell\'informativa completa del progetto.'**
  String get privMinorsB;

  /// No description provided for @privFootnote.
  ///
  /// In it, this message translates to:
  /// **'Questa è una sintesi. L\'informativa completa è nel repository del progetto (docs/legal/privacy-policy.md).'**
  String get privFootnote;

  /// No description provided for @profileFirstName.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get profileFirstName;

  /// No description provided for @profileLastName.
  ///
  /// In it, this message translates to:
  /// **'Cognome'**
  String get profileLastName;

  /// No description provided for @profileBirthDate.
  ///
  /// In it, this message translates to:
  /// **'Data di nascita'**
  String get profileBirthDate;

  /// No description provided for @profilePickDate.
  ///
  /// In it, this message translates to:
  /// **'Scegli la data'**
  String get profilePickDate;

  /// No description provided for @profilePronoun.
  ///
  /// In it, this message translates to:
  /// **'Pronome'**
  String get profilePronoun;

  /// No description provided for @pronounLui.
  ///
  /// In it, this message translates to:
  /// **'lui (maschile)'**
  String get pronounLui;

  /// No description provided for @pronounLei.
  ///
  /// In it, this message translates to:
  /// **'lei (femminile)'**
  String get pronounLei;

  /// No description provided for @pronounNeutro.
  ///
  /// In it, this message translates to:
  /// **'neutro'**
  String get pronounNeutro;

  /// No description provided for @pronounUnspecified.
  ///
  /// In it, this message translates to:
  /// **'preferisco non dirlo'**
  String get pronounUnspecified;

  /// No description provided for @profileOccupation.
  ///
  /// In it, this message translates to:
  /// **'Occupazione'**
  String get profileOccupation;

  /// No description provided for @wizardTitle.
  ///
  /// In it, this message translates to:
  /// **'Parlaci un po\' di te'**
  String get wizardTitle;

  /// No description provided for @wizardNote.
  ///
  /// In it, this message translates to:
  /// **'Questi dati restano sul tuo telefono e aiutano Eliza a rivolgersi a te. Puoi lasciarli vuoti o modificarli in seguito.'**
  String get wizardNote;

  /// No description provided for @skip.
  ///
  /// In it, this message translates to:
  /// **'Salta'**
  String get skip;

  /// No description provided for @profileSaved.
  ///
  /// In it, this message translates to:
  /// **'Profilo salvato'**
  String get profileSaved;

  /// No description provided for @onbConsentTitle.
  ///
  /// In it, this message translates to:
  /// **'Privacy e dati'**
  String get onbConsentTitle;

  /// No description provided for @onbAccept.
  ///
  /// In it, this message translates to:
  /// **'Accetto'**
  String get onbAccept;

  /// No description provided for @chatModelNeeded.
  ///
  /// In it, this message translates to:
  /// **'Per parlare con Eliza serve il modello AI. Scaricalo per iniziare.'**
  String get chatModelNeeded;

  /// No description provided for @homeMoodQuestionNamed.
  ///
  /// In it, this message translates to:
  /// **'Come ti senti oggi, {name}?'**
  String homeMoodQuestionNamed(Object name);

  /// No description provided for @homeMoodQuestionAnon.
  ///
  /// In it, this message translates to:
  /// **'Come ti senti oggi?'**
  String get homeMoodQuestionAnon;

  /// No description provided for @detailsTriggersTitle.
  ///
  /// In it, this message translates to:
  /// **'Fattori d\'influenza odierni (trigger)'**
  String get detailsTriggersTitle;

  /// No description provided for @detailsJournalTitle.
  ///
  /// In it, this message translates to:
  /// **'Diario libero (scrittura senza limiti)'**
  String get detailsJournalTitle;

  /// No description provided for @detailsJournalHint.
  ///
  /// In it, this message translates to:
  /// **'Scrivi liberamente come ti senti… I tuoi pensieri rimarranno privati sul dispositivo.'**
  String get detailsJournalHint;

  /// No description provided for @navDiary.
  ///
  /// In it, this message translates to:
  /// **'Diario'**
  String get navDiary;

  /// No description provided for @diaryEmpty.
  ///
  /// In it, this message translates to:
  /// **'Le tue voci appariranno qui. Registra il tuo umore per iniziare.'**
  String get diaryEmpty;

  /// No description provided for @onbProjectTag.
  ///
  /// In it, this message translates to:
  /// **'Project Open Well-Being'**
  String get onbProjectTag;

  /// No description provided for @onbWelcomeTitle.
  ///
  /// In it, this message translates to:
  /// **'Il benessere mentale, per tutti.'**
  String get onbWelcomeTitle;

  /// No description provided for @onbWelcomeBody.
  ///
  /// In it, this message translates to:
  /// **'Benvenuto su Open Well-Being, uno spazio digitale inclusivo e privato per monitorare il tuo stato d\'animo, coltivare sane abitudini ed esplorare pillole di psicologia comportamentale.'**
  String get onbWelcomeBody;

  /// No description provided for @onbPrivacyCardTitle.
  ///
  /// In it, this message translates to:
  /// **'Trasparenza e Privacy al 100%'**
  String get onbPrivacyCardTitle;

  /// No description provided for @onbPrivacyCardBody.
  ///
  /// In it, this message translates to:
  /// **'Gratis per sempre. Nessun paywall, nessun conto alla rovescia promozionale, nessun acquisto in-app. I tuoi diari e dati sull\'umore rimangono protetti localmente sul tuo dispositivo.'**
  String get onbPrivacyCardBody;

  /// No description provided for @onbNameQuestion.
  ///
  /// In it, this message translates to:
  /// **'Come possiamo chiamarti?'**
  String get onbNameQuestion;

  /// No description provided for @onbStartCta.
  ///
  /// In it, this message translates to:
  /// **'Iniziamo l\'esplorazione'**
  String get onbStartCta;

  /// No description provided for @onbGoalsTitle.
  ///
  /// In it, this message translates to:
  /// **'Quali sono i tuoi obiettivi di benessere?'**
  String get onbGoalsTitle;

  /// No description provided for @onbGoalsSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Seleziona una o più aree su cui vorresti lavorare oggi. Ci aiuterà a evidenziare i contenuti ideali nella tua Home.'**
  String get onbGoalsSubtitle;

  /// No description provided for @onbGoalSelfEsteem.
  ///
  /// In it, this message translates to:
  /// **'Sviluppare l\'Autostima'**
  String get onbGoalSelfEsteem;

  /// No description provided for @onbGoalStress.
  ///
  /// In it, this message translates to:
  /// **'Gestire lo Stress'**
  String get onbGoalStress;

  /// No description provided for @onbGoalRelationships.
  ///
  /// In it, this message translates to:
  /// **'Coltivare Relazioni Sane'**
  String get onbGoalRelationships;

  /// No description provided for @onbBack.
  ///
  /// In it, this message translates to:
  /// **'Indietro'**
  String get onbBack;

  /// No description provided for @onbSyncSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Puoi accedere con un account se desideri sincronizzare i dati su più dispositivi in futuro. In caso contrario, procedi in modalità Ospite: tutti i tuoi diari rimarranno esclusivamente su questo dispositivo.'**
  String get onbSyncSubtitle;

  /// No description provided for @onbSyncGoogle.
  ///
  /// In it, this message translates to:
  /// **'Sincronizza con Google'**
  String get onbSyncGoogle;

  /// No description provided for @onbSyncApple.
  ///
  /// In it, this message translates to:
  /// **'Sincronizza con Apple'**
  String get onbSyncApple;

  /// No description provided for @onbSyncNote.
  ///
  /// In it, this message translates to:
  /// **'Nessun obbligo: se premi \'Procedi in locale\', i dati verranno salvati unicamente nel database locale del tuo dispositivo (Privacy Totale).'**
  String get onbSyncNote;

  /// No description provided for @onbProceedLocal.
  ///
  /// In it, this message translates to:
  /// **'Procedi in locale'**
  String get onbProceedLocal;

  /// No description provided for @onbSyncSoon.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione non ancora disponibile'**
  String get onbSyncSoon;

  /// No description provided for @onbPhase.
  ///
  /// In it, this message translates to:
  /// **'Fase {n} di 3'**
  String onbPhase(int n);

  /// No description provided for @profileAdvancedTitle.
  ///
  /// In it, this message translates to:
  /// **'Info Progetto & Opzioni Avanzate'**
  String get profileAdvancedTitle;

  /// No description provided for @profileFreeBadge.
  ///
  /// In it, this message translates to:
  /// **'100% Free'**
  String get profileFreeBadge;

  /// No description provided for @profileProjectBody.
  ///
  /// In it, this message translates to:
  /// **'Questo progetto offre un\'alternativa completamente gratuita, aperta e privacy-first alle tradizionali app di benessere mentale commerciali. I tuoi dati restano esclusivamente all\'interno del tuo dispositivo.'**
  String get profileProjectBody;

  /// No description provided for @profileBullet1.
  ///
  /// In it, this message translates to:
  /// **'100% Gratuito, senza pubblicità o paywall'**
  String get profileBullet1;

  /// No description provided for @profileBullet2.
  ///
  /// In it, this message translates to:
  /// **'Privacy assoluta (i dati non lasciano mai il dispositivo)'**
  String get profileBullet2;

  /// No description provided for @profileBullet3.
  ///
  /// In it, this message translates to:
  /// **'Salvato in un archivio locale cifrato (AES-256)'**
  String get profileBullet3;

  /// No description provided for @profileActiveAreas.
  ///
  /// In it, this message translates to:
  /// **'Aree di lavoro attive'**
  String get profileActiveAreas;

  /// No description provided for @profileOfflineLocal.
  ///
  /// In it, this message translates to:
  /// **'Solo locale offline'**
  String get profileOfflineLocal;

  /// No description provided for @profileResetAll.
  ///
  /// In it, this message translates to:
  /// **'Resetta tutti i dati'**
  String get profileResetAll;

  /// No description provided for @profileResetBody.
  ///
  /// In it, this message translates to:
  /// **'Elimina in modo permanente tutti i tuoi dati locali (umore, diario, abitudini, profilo). Il modello AI scaricato resta. Operazione irreversibile.'**
  String get profileResetBody;

  /// No description provided for @habitsToday.
  ///
  /// In it, this message translates to:
  /// **'Abitudini di Oggi'**
  String get habitsToday;

  /// No description provided for @habitRoutine.
  ///
  /// In it, this message translates to:
  /// **'Routine'**
  String get habitRoutine;

  /// No description provided for @habitReminderShort.
  ///
  /// In it, this message translates to:
  /// **'Promemoria: {time}'**
  String habitReminderShort(Object time);

  /// No description provided for @homeDiaryBadge.
  ///
  /// In it, this message translates to:
  /// **'Wellness Diary'**
  String get homeDiaryBadge;

  /// No description provided for @settingsWhyEliza.
  ///
  /// In it, this message translates to:
  /// **'Perché Eliza'**
  String get settingsWhyEliza;

  /// No description provided for @whyElizaIntro.
  ///
  /// In it, this message translates to:
  /// **'Il nome «Eliza» ha radici profonde, che intrecciano informatica, teatro e mito antico.'**
  String get whyElizaIntro;

  /// No description provided for @whyElizaChatbotTitle.
  ///
  /// In it, this message translates to:
  /// **'ELIZA, il primo chatbot'**
  String get whyElizaChatbotTitle;

  /// No description provided for @whyElizaChatbotBody.
  ///
  /// In it, this message translates to:
  /// **'Creato da Joseph Weizenbaum al MIT tra il 1964 e il 1966, ELIZA è uno dei primissimi chatbot della storia. Il suo copione più celebre, DOCTOR, imitava un psicoterapeuta rispondendo con domande aperte. Pur essendo semplice, molte persone si confidavano con lei come con un essere umano: un primo, sorprendente segno del legame emotivo tra noi e le macchine.'**
  String get whyElizaChatbotBody;

  /// No description provided for @whyElizaShawTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliza Doolittle e il «Pigmalione» di Shaw'**
  String get whyElizaShawTitle;

  /// No description provided for @whyElizaShawBody.
  ///
  /// In it, this message translates to:
  /// **'Weizenbaum scelse il nome ispirandosi a Eliza Doolittle, protagonista di «Pigmalione» (1913) di George Bernard Shaw: una giovane fioraia che, attraverso l\'apprendimento, impara a esprimersi sempre meglio e si trasforma. Come lei, anche il chatbot poteva «essere educato» a conversare in modo via via più ricco.'**
  String get whyElizaShawBody;

  /// No description provided for @whyElizaOvidTitle.
  ///
  /// In it, this message translates to:
  /// **'Pigmalione e Galatea (Ovidio)'**
  String get whyElizaOvidTitle;

  /// No description provided for @whyElizaOvidBody.
  ///
  /// In it, this message translates to:
  /// **'Shaw a sua volta riprende il mito narrato da Ovidio nelle «Metamorfosi»: lo scultore Pigmalione crea una statua d\'avorio così perfetta da innamorarsene; la dea Venere le dona la vita ed essa diventa Galatea. È l\'archetipo della creazione che prende vita — lo stesso filo che unisce un mito antico a un chatbot moderno, fino a Eliza.'**
  String get whyElizaOvidBody;

  /// No description provided for @whyElizaOpenWikipedia.
  ///
  /// In it, this message translates to:
  /// **'Apri su Wikipedia'**
  String get whyElizaOpenWikipedia;

  /// No description provided for @onbBirthQuestion.
  ///
  /// In it, this message translates to:
  /// **'Data di nascita'**
  String get onbBirthQuestion;

  /// No description provided for @onbBirthHint.
  ///
  /// In it, this message translates to:
  /// **'Riservata e solo sul dispositivo: serve unicamente per abilitare la chat con Eliza (riservata ai 18+).'**
  String get onbBirthHint;

  /// No description provided for @chatAdultOnlyTitle.
  ///
  /// In it, this message translates to:
  /// **'Chat riservata ai maggiorenni'**
  String get chatAdultOnlyTitle;

  /// No description provided for @chatAdultOnlyBody.
  ///
  /// In it, this message translates to:
  /// **'La chat con Eliza è disponibile solo per gli utenti maggiorenni (18+). Il resto dell\'app rimane accessibile.'**
  String get chatAdultOnlyBody;

  /// No description provided for @chatAgeUnknownBody.
  ///
  /// In it, this message translates to:
  /// **'Per usare la chat con Eliza inserisci la tua data di nascita: è riservata ai maggiorenni (18+).'**
  String get chatAgeUnknownBody;

  /// No description provided for @chatSetBirthDate.
  ///
  /// In it, this message translates to:
  /// **'Inserisci data di nascita'**
  String get chatSetBirthDate;

  /// No description provided for @chatReport.
  ///
  /// In it, this message translates to:
  /// **'Segnala'**
  String get chatReport;

  /// No description provided for @chatReportTitle.
  ///
  /// In it, this message translates to:
  /// **'Segnala risposta'**
  String get chatReportTitle;

  /// No description provided for @chatReportIntro.
  ///
  /// In it, this message translates to:
  /// **'Aiutaci a migliorare Eliza. Si aprirà la tua app email: nessun dato viene inviato automaticamente e puoi modificare il messaggio prima di inviarlo.'**
  String get chatReportIntro;

  /// No description provided for @chatReportReasonOffensive.
  ///
  /// In it, this message translates to:
  /// **'Contenuto offensivo o inappropriato'**
  String get chatReportReasonOffensive;

  /// No description provided for @chatReportReasonHarmful.
  ///
  /// In it, this message translates to:
  /// **'Contenuto pericoloso o dannoso'**
  String get chatReportReasonHarmful;

  /// No description provided for @chatReportReasonInaccurate.
  ///
  /// In it, this message translates to:
  /// **'Informazione errata o fuorviante'**
  String get chatReportReasonInaccurate;

  /// No description provided for @chatReportReasonOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get chatReportReasonOther;

  /// No description provided for @chatReportSend.
  ///
  /// In it, this message translates to:
  /// **'Invia segnalazione'**
  String get chatReportSend;

  /// No description provided for @chatReportThanks.
  ///
  /// In it, this message translates to:
  /// **'Grazie per la segnalazione.'**
  String get chatReportThanks;

  /// No description provided for @chatReportEmailSubject.
  ///
  /// In it, this message translates to:
  /// **'Segnalazione risposta Eliza'**
  String get chatReportEmailSubject;

  /// No description provided for @chatReportEmailReason.
  ///
  /// In it, this message translates to:
  /// **'Motivo'**
  String get chatReportEmailReason;

  /// No description provided for @chatReportEmailResponse.
  ///
  /// In it, this message translates to:
  /// **'Risposta segnalata'**
  String get chatReportEmailResponse;

  /// No description provided for @chatReportEmailHint.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi qui eventuali dettagli.'**
  String get chatReportEmailHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
