import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/notifications/notification_scheduler.dart';
import '../data/habit_repository.dart';
import '../data/mood_repository.dart';
import '../data/profile_repository.dart';
import '../features/chat/ai_provider.dart';

/// Slot dei repository: il `main()` reale li sovrascrive dopo aver aperto i box
/// cifrati; i test li sovrascrivono con finti in memoria.
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => throw UnimplementedError('profileRepositoryProvider va sovrascritto'),
);

final moodRepositoryProvider = Provider<MoodRepository>(
  (ref) => throw UnimplementedError('moodRepositoryProvider va sovrascritto'),
);

final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => throw UnimplementedError('habitRepositoryProvider va sovrascritto'),
);

final notificationSchedulerProvider =
    Provider<NotificationScheduler>((ref) => const NoopNotificationScheduler());

final aiProviderProvider = Provider<AIProvider>((ref) => EchoAIProvider());

/// Contatore incrementato a ogni mutazione locale dei dati; le viste di lettura
/// lo osservano per rigenerarsi (reattività leggera senza repository stream).
final refreshTickProvider = StateProvider<int>((ref) => 0);

/// True se l'onboarding è già stato completato.
final appStartProvider = FutureProvider<bool>((ref) async {
  final profile = await ref.watch(profileRepositoryProvider).loadOrCreateGuest();
  return profile.onboardingCompleted;
});
