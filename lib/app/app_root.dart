import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/onboarding/onboarding_flow.dart';
import '../features/shell/app_shell.dart';
import '../l10n/app_localizations.dart';
import 'providers.dart';

class AppRoot extends ConsumerWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final start = ref.watch(appStartProvider);
    return start.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        body: Center(child: Text(AppLocalizations.of(context)!.appError('$e'))),
      ),
      data: (completed) => completed ? const AppShell() : const OnboardingFlow(),
    );
  }
}
