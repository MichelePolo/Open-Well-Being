// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Eliza';

  @override
  String get navHome => 'Home';

  @override
  String get navChat => 'Chat';

  @override
  String get navLibrary => 'Library';

  @override
  String get navProfile => 'Profile';

  @override
  String get navStats => 'Stats';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get continueLabel => 'Continue';

  @override
  String get close => 'Close';

  @override
  String get settings => 'Settings';

  @override
  String get privacy => 'Privacy';

  @override
  String appError(Object error) {
    return 'Error: $error';
  }

  @override
  String placeholderContent(Object label) {
    return 'Content: $label';
  }

  @override
  String get homeGreeting => 'Hi 👋';

  @override
  String homeMoodToday(Object mood, Object time) {
    return 'Today\'s mood: $mood ($time)';
  }

  @override
  String get homeTipOfDay => 'Tip of the Day';

  @override
  String contentMeta(Object category, Object minutes) {
    return '$category · $minutes min';
  }

  @override
  String tipMeta(Object title, Object minutes) {
    return '$title · $minutes min';
  }

  @override
  String get moodVeryBad => 'Tense';

  @override
  String get moodBad => 'Tired';

  @override
  String get moodNeutral => 'Neutral';

  @override
  String get moodGood => 'Calm';

  @override
  String get moodGreat => 'Happy';

  @override
  String get moodHowAreYou => 'How are you feeling?';

  @override
  String moodRecorded(Object mood) {
    return 'Mood recorded: $mood';
  }

  @override
  String get moodAddDetails => 'Add details';

  @override
  String get moodDetails => 'Details';

  @override
  String get moodTalkToEliza => 'Want to talk about it with Eliza? 💬';

  @override
  String get detailsWhatInfluenced => 'What influenced it?';

  @override
  String get detailsJournalOptional => 'Journal (optional)';

  @override
  String get habitCategoryMentalHealth => 'Mental health';

  @override
  String get habitCategoryBody => 'Body';

  @override
  String get habitCategoryProductivity => 'Productivity';

  @override
  String get habitCategoryRest => 'Rest';

  @override
  String get dayMon => 'Mon';

  @override
  String get dayTue => 'Tue';

  @override
  String get dayWed => 'Wed';

  @override
  String get dayThu => 'Thu';

  @override
  String get dayFri => 'Fri';

  @override
  String get daySat => 'Sat';

  @override
  String get daySun => 'Sun';

  @override
  String get habitWhatToMake => 'What do you want to turn into a habit?';

  @override
  String get habitEveryDay => 'Every day';

  @override
  String get habitChosenDays => 'Chosen days';

  @override
  String get habitReceiveReminder => 'Receive a reminder';

  @override
  String habitReminderAt(Object time) {
    return 'Reminder at $time';
  }

  @override
  String get habitPermissionNeeded =>
      'Reminders need notification permission. Enable it in Settings.';

  @override
  String get openSettings => 'Settings';

  @override
  String get habitsYourHabits => 'Your habits';

  @override
  String get habitsTodo => 'To do';

  @override
  String get habitsDone => 'Done';

  @override
  String habitsSectionCount(Object title, Object count) {
    return '$title · $count';
  }

  @override
  String get habitsAdd => 'Add habit';

  @override
  String get libArticles => 'Articles';

  @override
  String get libSounds => 'Sounds';

  @override
  String get libAll => 'All';

  @override
  String get readerDisclaimer =>
      'Educational content, not a substitute for medical advice.';

  @override
  String get miniPlayerStop => 'Stop';

  @override
  String get a11yPlay => 'Play';

  @override
  String get a11yPause => 'Pause';

  @override
  String get onbTagline => 'An app for you, 100% free and private.';

  @override
  String get onbStart => 'Start';

  @override
  String get onbWhatToWorkOn => 'What do you want to work on?';

  @override
  String get onbSyncTitle => 'Account Sync (Optional)';

  @override
  String get onbSyncBody =>
      'You can create an account later. Your data stays on your phone.';

  @override
  String get onbContinueGuest => 'Continue as guest';

  @override
  String get onbGoalAnxiety => 'Reduce Anxiety';

  @override
  String get onbGoalProcrastination => 'Procrastination';

  @override
  String get onbGoalSleep => 'Improve Sleep';

  @override
  String get onbGoalProductivity => 'Boost Productivity';

  @override
  String get onbGoalAwareness => 'Awareness';

  @override
  String get statsWeek => 'Week';

  @override
  String get statsMonth => 'Month';

  @override
  String get statsYear => 'Year';

  @override
  String get statsProgress => 'Progress';

  @override
  String get statsMoodTrend => 'Mood trend';

  @override
  String get statsNoData => '— no data in this period';

  @override
  String statsStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Streak: $_temp0';
  }

  @override
  String get statsInsights => 'Your insights';

  @override
  String get statsKeepLogging => 'Keep logging to discover your trends.';

  @override
  String get infoTitle => 'About the project';

  @override
  String get infoTagline =>
      'A free, open-source mental well-being app. Your data stays on your device: no mandatory account, no ads, no tracking.';

  @override
  String get infoPrivacyHeading => 'Privacy';

  @override
  String get infoPrivacyBody =>
      'In guest mode your journals and moods never leave the phone.';

  @override
  String get infoImportantHeading => 'Important';

  @override
  String get infoImportantBody =>
      'Open Well-Being is not a medical service nor an emergency service. In a crisis, contact a professional or emergency numbers.';

  @override
  String get chatCrisis =>
      'It sounds like you\'re going through a really difficult time.';

  @override
  String get chatHint => 'Write to Eliza…';

  @override
  String get chatSend => 'Send';

  @override
  String get chatTyping => 'Eliza is typing…';

  @override
  String get settingsLoading => 'Loading…';

  @override
  String settingsGuestMode(Object count) {
    return 'Mode: guest · Goals: $count';
  }

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsAiAssistant => 'AI assistant';

  @override
  String get settingsAiOnDevice => 'On-device (recommended)';

  @override
  String get settingsAiByoKey => 'Use my own key (BYO)';

  @override
  String get settingsByoWarning =>
      'Your messages will be sent to the chosen cloud provider — off your device.';

  @override
  String get settingsModelAbsent => 'Model not downloaded';

  @override
  String settingsModelDownloading(Object pct) {
    return 'Downloading… $pct%';
  }

  @override
  String get settingsModelReady => 'Model ready';

  @override
  String get settingsDownloadModel => 'Download AI model';

  @override
  String get settingsDownloadSize => '~2.6 GB · Wi-Fi recommended';

  @override
  String get settingsInfoProject => 'About the project';

  @override
  String get settingsExport => 'Export my data';

  @override
  String get settingsExported => 'Data exported';

  @override
  String get settingsExportError => 'Error during export';

  @override
  String get settingsDeleteAll => 'Delete all data';

  @override
  String get settingsDeleteConfirmBody =>
      'This permanently deletes all your data. It cannot be undone.';

  @override
  String get settingsDelete => 'Delete';

  @override
  String get settingsDeleted => 'All data has been deleted';

  @override
  String get learnCatAnxiety => 'Anxiety';

  @override
  String get learnCatProductivity => 'Productivity';

  @override
  String get learnCatSleep => 'Sleep';

  @override
  String get learnCatMindfulness => 'Mindfulness';

  @override
  String get soundCatSleep => 'Sleep';

  @override
  String get soundCatFocus => 'Focus';

  @override
  String get soundCatMeditation => 'Meditation';

  @override
  String get trigWork => 'Work';

  @override
  String get trigFamily => 'Family';

  @override
  String get trigStudy => 'Study / University';

  @override
  String get trigFriends => 'Friends';

  @override
  String get trigRelationship => 'Relationship';

  @override
  String get trigHealth => 'Health';

  @override
  String get trigLackOfSleep => 'Lack of sleep';

  @override
  String get trigFreeTime => 'Free time';

  @override
  String get trigFinances => 'Finances';

  @override
  String get trigWeather => 'Weather';

  @override
  String insightHabitMood(Object habit) {
    return 'On days when you complete \"$habit\", your average mood is higher.';
  }

  @override
  String insightTriggerMood(Object trigger) {
    return 'When \"$trigger\" is among the factors, your average mood tends to be lower.';
  }

  @override
  String get emergencyDisclaimer =>
      'I\'m not an emergency service nor a substitute for a doctor. If you\'re thinking of harming yourself, reach out to someone who can help right away.';

  @override
  String get emCall => 'Call';

  @override
  String get emName112 => 'Emergency (EU)';

  @override
  String get emDesc112 => 'Single emergency number.';

  @override
  String get emDescTelefonoAmico =>
      'A listening line for those feeling alone or in difficulty.';

  @override
  String get emDescSamaritans => 'Support for those in crisis.';

  @override
  String get emDescAzzurro => 'Listening and help for children and teens.';

  @override
  String get privTitle => 'Privacy policy';

  @override
  String get privUpdated => 'Last updated: 2026-06-23 · pre-release draft';

  @override
  String get privInBriefH => 'In short';

  @override
  String get privInBriefB =>
      'Open Well-Being is a local-first app: your data (mood, journal, habits, profile, conversations with the assistant) stays on your device. No mandatory account, no ads, no tracking. The AI assistant runs entirely on the device.';

  @override
  String get privDataH => 'What data and where';

  @override
  String get privDataB =>
      'Mood and check-ins, habits, profile and conversations with \"Eliza\" are stored locally in an encrypted store (AES-256). Your profile may include a few details you optionally provide (first name, last name, date of birth, pronoun, occupation): they stay only on your device, are used to personalize the assistant, and are never sent to a server. We do not collect location, advertising identifiers, or usage analytics.';

  @override
  String get privNetH => 'Network';

  @override
  String get privNetB =>
      'The app works offline. The only network interactions are: the one-time download of the AI model from Hugging Face (a third party that may log technical data such as your IP per its own policy; none of your personal data is included) and opening the dialer to call emergency numbers. The assistant\'s inference happens locally.';

  @override
  String get privNoSaleH => 'No profiling, ads, or sale';

  @override
  String get privNoSaleB =>
      'We do not profile for advertising, we do not show ads, and we do not sell or share your data with third parties.';

  @override
  String get privControlsH => 'Your controls';

  @override
  String get privControlsB =>
      'You can export your data and delete it entirely (\"Delete all data\") from Settings. Uninstalling the app removes the local data.';

  @override
  String get privSecurityH => 'Security';

  @override
  String get privSecurityB =>
      'Local data is encrypted at rest (AES-256); the key is kept in the system\'s secure storage. Protecting your device (screen lock, updates) contributes to overall security.';

  @override
  String get privMinorsH => 'Minors and contacts';

  @override
  String get privMinorsB =>
      'The app may optionally ask for a few personal details (e.g. name, date of birth), which stay on your device; no field is required. It is not intended to collect data from minors. For privacy questions, use the contact listed in the project\'s full policy.';

  @override
  String get privFootnote =>
      'This is a summary. The full policy is in the project repository (docs/legal/privacy-policy.md).';

  @override
  String get profileFirstName => 'First name';

  @override
  String get profileLastName => 'Last name';

  @override
  String get profileBirthDate => 'Date of birth';

  @override
  String get profilePickDate => 'Pick a date';

  @override
  String get profilePronoun => 'Pronoun';

  @override
  String get pronounLui => 'he (masculine)';

  @override
  String get pronounLei => 'she (feminine)';

  @override
  String get pronounNeutro => 'neutral';

  @override
  String get pronounUnspecified => 'prefer not to say';

  @override
  String get profileOccupation => 'Occupation';

  @override
  String get wizardTitle => 'Tell us a bit about you';

  @override
  String get wizardNote =>
      'This data stays on your phone and helps Eliza address you. You can leave it blank or edit it later.';

  @override
  String get skip => 'Skip';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get onbConsentTitle => 'Privacy & data';

  @override
  String get onbAccept => 'I accept';

  @override
  String get chatModelNeeded =>
      'To chat with Eliza you need the AI model. Download it to get started.';

  @override
  String homeMoodQuestionNamed(Object name) {
    return 'How are you feeling today, $name?';
  }

  @override
  String get homeMoodQuestionAnon => 'How are you feeling today?';

  @override
  String get detailsTriggersTitle => 'Today\'s influencing factors (triggers)';

  @override
  String get detailsJournalTitle => 'Free journal (write without limits)';

  @override
  String get detailsJournalHint =>
      'Write freely about how you feel… Your thoughts stay private on your device.';

  @override
  String get navDiary => 'Diary';

  @override
  String get diaryEmpty =>
      'Your entries will appear here. Log your mood to get started.';

  @override
  String get onbProjectTag => 'Project Open Well-Being';

  @override
  String get onbWelcomeTitle => 'Mental well-being, for everyone.';

  @override
  String get onbWelcomeBody =>
      'Welcome to Open Well-Being, an inclusive and private digital space to track your mood, build healthy habits, and explore bites of behavioral psychology.';

  @override
  String get onbPrivacyCardTitle => '100% Transparency & Privacy';

  @override
  String get onbPrivacyCardBody =>
      'Free forever. No paywall, no promotional countdown, no in-app purchases. Your journals and mood data stay protected locally on your device.';

  @override
  String get onbNameQuestion => 'What can we call you?';

  @override
  String get onbStartCta => 'Let\'s start exploring';

  @override
  String get onbGoalsTitle => 'What are your well-being goals?';

  @override
  String get onbGoalsSubtitle =>
      'Select one or more areas you\'d like to work on today. It helps us highlight the right content on your Home.';

  @override
  String get onbGoalSelfEsteem => 'Build Self-Esteem';

  @override
  String get onbGoalStress => 'Manage Stress';

  @override
  String get onbGoalRelationships => 'Nurture Healthy Relationships';

  @override
  String get onbBack => 'Back';

  @override
  String get onbSyncSubtitle =>
      'You can sign in with an account if you want to sync your data across devices in the future. Otherwise, continue as Guest: all your journals stay solely on this device.';

  @override
  String get onbSyncGoogle => 'Sync with Google';

  @override
  String get onbSyncApple => 'Sync with Apple';

  @override
  String get onbSyncNote =>
      'No obligation: if you tap \'Continue locally\', your data is saved only in your device\'s local database (Total Privacy).';

  @override
  String get onbProceedLocal => 'Continue locally';

  @override
  String get onbSyncSoon => 'Sync is not available yet';

  @override
  String onbPhase(int n) {
    return 'Step $n of 3';
  }

  @override
  String get profileAdvancedTitle => 'Project Info & Advanced Options';

  @override
  String get profileFreeBadge => '100% Free';

  @override
  String get profileProjectBody =>
      'This project offers a completely free, open, privacy-first alternative to traditional commercial mental well-being apps. Your data stays solely on your device.';

  @override
  String get profileBullet1 => '100% Free, no ads or paywall';

  @override
  String get profileBullet2 =>
      'Absolute privacy (data never leaves your device)';

  @override
  String get profileBullet3 => 'Stored in an encrypted local store (AES-256)';

  @override
  String get profileActiveAreas => 'Active focus areas';

  @override
  String get profileOfflineLocal => 'Local-only, offline';

  @override
  String get profileResetAll => 'Reset all data';

  @override
  String get profileResetBody =>
      'Permanently deletes all your local data (mood, journal, habits, profile). The downloaded AI model stays. This cannot be undone.';

  @override
  String get habitsToday => 'Today\'s habits';

  @override
  String get habitRoutine => 'Routine';

  @override
  String habitReminderShort(Object time) {
    return 'Reminder: $time';
  }

  @override
  String get homeDiaryBadge => 'Wellness Diary';

  @override
  String get settingsWhyEliza => 'Why Eliza';

  @override
  String get whyElizaIntro =>
      'The name “Eliza” has deep roots, weaving together computing, theatre and ancient myth.';

  @override
  String get whyElizaChatbotTitle => 'ELIZA, the first chatbot';

  @override
  String get whyElizaChatbotBody =>
      'Built by Joseph Weizenbaum at MIT between 1964 and 1966, ELIZA is one of the very first chatbots. Its most famous script, DOCTOR, mimicked a psychotherapist by replying with open questions. Though simple, many people confided in it as if it were human — an early, striking sign of the emotional bond between us and machines.';

  @override
  String get whyElizaShawTitle => 'Eliza Doolittle and Shaw\'s “Pygmalion”';

  @override
  String get whyElizaShawBody =>
      'Weizenbaum picked the name after Eliza Doolittle, the heroine of George Bernard Shaw\'s “Pygmalion” (1913): a young flower girl who, through learning, speaks ever more refinedly and transforms. Like her, the chatbot could be “taught” to converse in richer and richer ways.';

  @override
  String get whyElizaOvidTitle => 'Pygmalion and Galatea (Ovid)';

  @override
  String get whyElizaOvidBody =>
      'Shaw in turn draws on the myth told by Ovid in the “Metamorphoses”: the sculptor Pygmalion carves an ivory statue so perfect he falls in love with it; the goddess Venus brings it to life and it becomes Galatea. It is the archetype of creation coming alive — the same thread linking an ancient myth to a modern chatbot, all the way to Eliza.';

  @override
  String get whyElizaOpenWikipedia => 'Open on Wikipedia';

  @override
  String get onbBirthQuestion => 'Date of birth';

  @override
  String get onbBirthHint =>
      'Private and on-device only: used solely to enable the chat with Eliza (reserved for ages 18+).';

  @override
  String get chatAdultOnlyTitle => 'Chat for adults only';

  @override
  String get chatAdultOnlyBody =>
      'The chat with Eliza is available only to users aged 18 or older. The rest of the app stays accessible.';

  @override
  String get chatAgeUnknownBody =>
      'To use the chat with Eliza, please enter your date of birth: it\'s reserved for adults (18+).';

  @override
  String get chatSetBirthDate => 'Enter date of birth';

  @override
  String get chatReport => 'Report';

  @override
  String get chatReportTitle => 'Report response';

  @override
  String get chatReportIntro =>
      'Help us improve Eliza. Your email app will open: nothing is sent automatically and you can edit the message before sending.';

  @override
  String get chatReportReasonOffensive => 'Offensive or inappropriate content';

  @override
  String get chatReportReasonHarmful => 'Dangerous or harmful content';

  @override
  String get chatReportReasonInaccurate =>
      'Inaccurate or misleading information';

  @override
  String get chatReportReasonOther => 'Other';

  @override
  String get chatReportSend => 'Send report';

  @override
  String get chatReportThanks => 'Thanks for your report.';

  @override
  String get chatReportEmailSubject => 'Eliza response report';

  @override
  String get chatReportEmailReason => 'Reason';

  @override
  String get chatReportEmailResponse => 'Reported response';

  @override
  String get chatReportEmailHint => 'Add any details here.';
}
