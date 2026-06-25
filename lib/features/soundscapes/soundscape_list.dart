import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'playback_controller.dart';
import 'soundscape_catalog.dart';
import 'soundscape_track.dart';

/// Gradienti delle thumbnail, ciclati per dare varietà alla lista.
const List<List<Color>> _gradients = [
  [Color(0xFF1F6F54), Color(0xFF0B3D2E)], // verde
  [Color(0xFF2B3A52), Color(0xFF131C2B)], // navy
  [Color(0xFF5B2A86), Color(0xFF311B5B)], // viola
  [Color(0xFFC2410C), Color(0xFF7A1F12)], // arancio→rosso
  [Color(0xFF0E6BA8), Color(0xFF073B57)], // blu
  [Color(0xFF1F7A6E), Color(0xFF0C3B36)], // teal
];

const Color _slate = Color(0xFF94A3B8);

class SoundscapeList extends ConsumerWidget {
  const SoundscapeList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(playbackControllerProvider);
    final ctrl = ref.read(playbackControllerProvider.notifier);
    final lang = Localizations.localeOf(context).languageCode;
    final t = Theme.of(context).textTheme;
    final tracks = soundscapes(lang: lang);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      itemCount: tracks.length,
      itemBuilder: (context, i) {
        final track = tracks[i];
        final playing = state.track?.id == track.id && state.isPlaying;
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              _PlayThumb(
                gradient: _gradients[i % _gradients.length],
                playing: playing,
                label: playing ? l10n.a11yPause : l10n.a11yPlay,
                onTap: () => playing ? ctrl.pause() : ctrl.play(track),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(track.title,
                        style: t.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700, color: AppColors.textDark)),
                    const SizedBox(height: 2),
                    Text(
                      l10n
                          .contentMeta(soundscapeCategoryLabel(l10n, track.category),
                              track.minutes)
                          .toUpperCase(),
                      style: t.labelMedium
                          ?.copyWith(color: _slate, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PlayThumb extends StatelessWidget {
  const _PlayThumb({
    required this.gradient,
    required this.playing,
    required this.label,
    required this.onTap,
  });
  final List<Color> gradient;
  final bool playing;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(
            playing ? Icons.pause : Icons.play_arrow,
            color: Colors.white,
            size: 30,
          ),
        ),
      ),
    );
  }
}
