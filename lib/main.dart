import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app_root.dart';
import 'app/providers.dart';
import 'core/security/encryption_key_provider.dart';
import 'core/security/secure_key_store.dart';
import 'core/storage/local_database.dart';
import 'core/theme/app_theme.dart';
import 'data/habit_repository.dart';
import 'data/mood_repository.dart';
import 'data/profile_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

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
      title: 'Open Well-Being',
      theme: buildAppTheme(),
      home: const AppRoot(),
    );
  }
}
