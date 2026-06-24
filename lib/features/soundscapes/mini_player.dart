import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import 'playback_controller.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playbackControllerProvider);
    final ctrl = ref.read(playbackControllerProvider.notifier);
    final track = state.track;
    if (track == null) return const SizedBox.shrink();
    return Material(
      elevation: 8,
      child: ListTile(
        title: Text(track.title),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(state.isPlaying ? Icons.pause : Icons.play_arrow),
              tooltip: state.isPlaying
                  ? AppLocalizations.of(context)!.a11yPause
                  : AppLocalizations.of(context)!.a11yPlay,
              onPressed: () => state.isPlaying ? ctrl.pause() : ctrl.resume(),
            ),
            IconButton(
              icon: const Icon(Icons.stop),
              tooltip: AppLocalizations.of(context)!.miniPlayerStop,
              onPressed: ctrl.stop,
            ),
          ],
        ),
      ),
    );
  }
}
