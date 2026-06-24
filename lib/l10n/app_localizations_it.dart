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
  String get moodVeryBad => 'Teso';

  @override
  String get moodBad => 'Stanco';

  @override
  String get moodNeutral => 'Neutro';

  @override
  String get moodGood => 'Sereno';

  @override
  String get moodGreat => 'Felice';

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
  String get moodTalkToEliza => 'Vuoi parlarne con Eliza? 💬';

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
  String get a11yPlay => 'Riproduci';

  @override
  String get a11yPause => 'Pausa';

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
  String get chatHint => 'Scrivi a Eliza…';

  @override
  String get chatSend => 'Invia';

  @override
  String get chatTyping => 'Eliza sta scrivendo…';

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

  @override
  String get learnCatAnxiety => 'Ansia';

  @override
  String get learnCatProductivity => 'Produttività';

  @override
  String get learnCatSleep => 'Sonno';

  @override
  String get learnCatMindfulness => 'Consapevolezza';

  @override
  String get soundCatSleep => 'Sonno';

  @override
  String get soundCatFocus => 'Focus';

  @override
  String get soundCatMeditation => 'Meditazione';

  @override
  String get trigWork => 'Lavoro';

  @override
  String get trigFamily => 'Famiglia';

  @override
  String get trigStudy => 'Studio / Università';

  @override
  String get trigFriends => 'Amici';

  @override
  String get trigRelationship => 'Relazione di Coppia';

  @override
  String get trigHealth => 'Salute';

  @override
  String get trigLackOfSleep => 'Mancanza di Sonno';

  @override
  String get trigFreeTime => 'Tempo Libero';

  @override
  String get trigFinances => 'Finanze';

  @override
  String get trigWeather => 'Tempo Atmosferico';

  @override
  String insightHabitMood(Object habit) {
    return 'Nei giorni in cui completi «$habit», il tuo umore medio è più alto.';
  }

  @override
  String insightTriggerMood(Object trigger) {
    return 'Quando tra i fattori c\'è «$trigger», il tuo umore medio tende a essere più basso.';
  }

  @override
  String get emergencyDisclaimer =>
      'Non sono un servizio di emergenza né un sostituto di un medico. Se stai pensando di farti del male, contatta subito qualcuno che può aiutarti.';

  @override
  String get emCall => 'Chiama';

  @override
  String get emName112 => 'Emergenza (UE)';

  @override
  String get emDesc112 => 'Numero unico di emergenza.';

  @override
  String get emDescTelefonoAmico =>
      'Ascolto per chi si sente solo o in difficoltà.';

  @override
  String get emDescSamaritans => 'Supporto per chi è in crisi.';

  @override
  String get emDescAzzurro => 'Ascolto e aiuto per bambini e adolescenti.';

  @override
  String get privTitle => 'Informativa sulla privacy';

  @override
  String get privUpdated =>
      'Ultimo aggiornamento: 2026-06-23 · bozza pre-rilascio';

  @override
  String get privInBriefH => 'In breve';

  @override
  String get privInBriefB =>
      'Open Well-Being è un\'app local-first: i tuoi dati (umore, diario, abitudini, profilo, conversazioni con l\'assistente) restano sul tuo dispositivo. Nessun account obbligatorio, nessuna pubblicità, nessun tracciamento. L\'assistente AI funziona interamente sul dispositivo.';

  @override
  String get privDataH => 'Quali dati e dove';

  @override
  String get privDataB =>
      'Umore e check-in, abitudini, profilo e le conversazioni con \"Eliza\" sono salvati localmente in un archivio cifrato (AES-256). Il profilo può includere alcuni dati che fornisci in modo facoltativo (nome, cognome, data di nascita, pronome, occupazione): restano solo sul tuo dispositivo, servono a personalizzare l\'assistente e non vengono mai inviati a un server. Non raccogliamo posizione, identificativi pubblicitari né dati analitici d\'uso.';

  @override
  String get privNetH => 'Rete';

  @override
  String get privNetB =>
      'L\'app funziona offline. Le uniche interazioni di rete sono: il download una tantum del modello AI da Hugging Face (un fornitore terzo, che può registrare dati tecnici come l\'IP secondo la sua informativa; nessun tuo dato personale è incluso) e l\'apertura del dialer per chiamare i numeri di emergenza. L\'inferenza dell\'assistente avviene in locale.';

  @override
  String get privNoSaleH => 'Niente profilazione, pubblicità o vendita';

  @override
  String get privNoSaleB =>
      'Non profiliamo a fini pubblicitari, non mostriamo annunci e non vendiamo né condividiamo i tuoi dati con terzi.';

  @override
  String get privControlsH => 'I tuoi controlli';

  @override
  String get privControlsB =>
      'Puoi esportare i tuoi dati e cancellarli del tutto (\"Cancella tutti i dati\") dalle Impostazioni. Disinstallando l\'app, i dati locali vengono rimossi.';

  @override
  String get privSecurityH => 'Sicurezza';

  @override
  String get privSecurityB =>
      'I dati locali sono cifrati a riposo (AES-256); la chiave è custodita nello storage sicuro del sistema. La protezione del dispositivo (blocco schermo, aggiornamenti) contribuisce alla sicurezza complessiva.';

  @override
  String get privMinorsH => 'Minori e contatti';

  @override
  String get privMinorsB =>
      'L\'app può chiederti facoltativamente alcuni dati anagrafici (es. nome, data di nascita), che restano sul dispositivo; nessun campo è obbligatorio. Non è destinata alla raccolta di dati da minori. Per domande sulla privacy, usa il contatto indicato nell\'informativa completa del progetto.';

  @override
  String get privFootnote =>
      'Questa è una sintesi. L\'informativa completa è nel repository del progetto (docs/legal/privacy-policy.md).';

  @override
  String get profileFirstName => 'Nome';

  @override
  String get profileLastName => 'Cognome';

  @override
  String get profileBirthDate => 'Data di nascita';

  @override
  String get profilePickDate => 'Scegli la data';

  @override
  String get profilePronoun => 'Pronome';

  @override
  String get pronounLui => 'lui (maschile)';

  @override
  String get pronounLei => 'lei (femminile)';

  @override
  String get pronounNeutro => 'neutro';

  @override
  String get pronounUnspecified => 'preferisco non dirlo';

  @override
  String get profileOccupation => 'Occupazione';

  @override
  String get wizardTitle => 'Parlaci un po\' di te';

  @override
  String get wizardNote =>
      'Questi dati restano sul tuo telefono e aiutano Eliza a rivolgersi a te. Puoi lasciarli vuoti o modificarli in seguito.';

  @override
  String get skip => 'Salta';

  @override
  String get profileSaved => 'Profilo salvato';

  @override
  String get onbConsentTitle => 'Privacy e dati';

  @override
  String get onbAccept => 'Accetto';

  @override
  String get chatModelNeeded =>
      'Per parlare con Eliza serve il modello AI. Scaricalo per iniziare.';

  @override
  String homeMoodQuestionNamed(Object name) {
    return 'Come ti senti oggi, $name?';
  }

  @override
  String get homeMoodQuestionAnon => 'Come ti senti oggi?';

  @override
  String get detailsTriggersTitle => 'Fattori d\'influenza odierni (trigger)';

  @override
  String get detailsJournalTitle => 'Diario libero (scrittura senza limiti)';

  @override
  String get detailsJournalHint =>
      'Scrivi liberamente come ti senti… I tuoi pensieri rimarranno privati sul dispositivo.';

  @override
  String get navDiary => 'Diario';

  @override
  String get diaryEmpty =>
      'Le tue voci appariranno qui. Registra il tuo umore per iniziare.';
}
