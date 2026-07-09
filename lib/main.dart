import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:flutter_gemma_litertlm/flutter_gemma_litertlm.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app_root.dart';
import 'app/providers.dart';
import 'l10n/app_localizations.dart';
import 'core/security/encryption_key_provider.dart';
import 'core/security/secure_key_store.dart';
import 'core/storage/local_database.dart';
import 'core/theme/app_theme.dart';
import 'data/habit_repository.dart';
import 'data/mood_repository.dart';
import 'data/profile_repository.dart';
import 'core/notifications/local_notification_scheduler.dart';
import 'features/chat/gemma_llm_engine.dart';
import 'features/chat/phone_dialer.dart';
import 'features/chat/url_launcher_phone_dialer.dart';
import 'features/soundscapes/audio_service_backend.dart';
import 'features/soundscapes/owb_audio_handler.dart';
import 'features/soundscapes/playback_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // AI on-device (Gemma) — registra l'engine MediaPipe (.task). Il token HF per
  // i modelli gated è iniettato via --dart-define-from-file=config.json
  // (HUGGINGFACE_TOKEN); mai committato.
  await FlutterGemma.initialize(
    inferenceEngines: const [LiteRtLmEngine()],
    huggingFaceToken: const String.fromEnvironment('HUGGINGFACE_TOKEN'),
  );
  final gemmaEngine = GemmaLlmEngine();
  // Se il modello è già su disco (riavvio), lo stato parte 'ready' (no re-download).
  await gemmaEngine.refreshStatus();

  // Notifiche locali reali (promemoria abitudini) — init + permesso.
  final notifications = await LocalNotificationScheduler.create();

  // Audio in background + lock-screen (foreground service + MediaSession).
  final audioHandler = await AudioService.init(
    builder: OwbAudioHandler.new,
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.openwellbeing.audio',
      androidNotificationChannelName: 'Soundscapes',
      androidStopForegroundOnPause: true,
    ),
  );

  final db = LocalDatabase(EncryptionKeyProvider(FlutterSecureKeyStore()));
  await db.init();
  final profileBox = await db.openEncryptedBox(profileBoxName);
  final moodBox = await db.openEncryptedBox(moodBoxName);
  final habitBox = await db.openEncryptedBox(habitBoxName);

  runApp(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(ProfileRepository(profileBox)),
        moodRepositoryProvider.overrideWithValue(MoodRepository(moodBox)),
        habitRepositoryProvider.overrideWithValue(HabitRepository(habitBox)),
        llmEngineProvider.overrideWithValue(gemmaEngine),
        notificationSchedulerProvider.overrideWithValue(notifications),
        phoneDialerProvider.overrideWithValue(const UrlLauncherPhoneDialer()),
        audioBackendProvider.overrideWithValue(AudioServiceBackend(audioHandler)),
      ],
      child: const OpenWellBeingApp(),
    ),
  );
}

class OpenWellBeingApp extends StatelessWidget {
  const OpenWellBeingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx)!.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildAppTheme(),
      home: const AppRoot(),
    );
  }
}
