import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import 'playback_controller.dart';
import 'soundscape_catalog.dart';
import 'soundscape_track.dart';

class SoundscapeList extends ConsumerWidget {
  const SoundscapeList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(playbackControllerProvider);
    final ctrl = ref.read(playbackControllerProvider.notifier);
    final lang = Localizations.localeOf(context).languageCode;
    return ListView(
      children: [
        for (final t in soundscapes(lang: lang))
          Card(
            child: ListTile(
              title: Text(t.title),
              subtitle: Text(l10n.contentMeta(soundscapeCategoryLabel(l10n, t.category), t.minutes)),
              trailing: IconButton(
                tooltip: (state.track?.id == t.id && state.isPlaying)
                    ? l10n.a11yPause
                    : l10n.a11yPlay,
                icon: Icon(
                  (state.track?.id == t.id && state.isPlaying)
                      ? Icons.pause
                      : Icons.play_arrow,
                ),
                onPressed: () {
                  if (state.track?.id == t.id && state.isPlaying) {
                    ctrl.pause();
                  } else {
                    ctrl.play(t);
                  }
                },
              ),
            ),
          ),
      ],
    );
  }
}
