import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/l10n/app_localizations.dart';
import 'package:open_well_being/features/soundscapes/mini_player.dart';
import 'package:open_well_being/features/soundscapes/playback_controller.dart';
import 'package:open_well_being/features/soundscapes/soundscape_catalog.dart';
import 'package:open_well_being/features/soundscapes/soundscape_list.dart';

import 'package:open_well_being/features/soundscapes/audio_backend.dart';
import 'package:open_well_being/features/soundscapes/soundscape_track.dart';

void main() {
  testWidgets('play di un brano mostra il mini-player col titolo', (tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),

        home: Scaffold(
          body: Column(children: [Expanded(child: SoundscapeList()), MiniPlayer()]),
        ),
      ),
    ));
    await tester.pump();

    final first = soundscapeCatalog.first;
    expect(find.text(first.title), findsWidgets);

    // play del primo brano
    await tester.tap(find.byIcon(Icons.play_arrow).first);
    await tester.pump();

    // il mini-player ora mostra il titolo del brano e l'icona pausa
    expect(find.byIcon(Icons.pause), findsWidgets);
  });

  testWidgets('stop button nel mini-player ferma la riproduzione', (tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),

        home: Scaffold(
          body: Column(children: [Expanded(child: SoundscapeList()), MiniPlayer()]),
        ),
      ),
    ));
    await tester.pump();

    // play del primo brano
    await tester.tap(find.byIcon(Icons.play_arrow).first);
    await tester.pumpAndSettle();

    // il mini-player mostra il titolo
    expect(find.byIcon(Icons.pause), findsWidgets);
    // e il pulsante stop esiste
    expect(find.byIcon(Icons.stop), findsWidgets);

    // tap del pulsante stop
    await tester.tap(find.byIcon(Icons.stop));
    await tester.pump(); // single frame pump, not settle

    // dopo lo stop, il mini-player scompare (il titolo non è più visibile)
    expect(find.byIcon(Icons.pause), findsNothing);
    expect(find.byIcon(Icons.stop), findsNothing);
  });

  test('stop azzera il provider state', () async {
    final backend = _MockAudioBackend();
    final container = ProviderContainer(
      overrides: [audioBackendProvider.overrideWithValue(backend)],
    );
    addTearDown(container.dispose);

    final track = soundscapeCatalog.first;
    final ctrl = container.read(playbackControllerProvider.notifier);

    await ctrl.play(track);
    expect(container.read(playbackControllerProvider).track, isNotNull);

    await ctrl.stop();
    expect(container.read(playbackControllerProvider).track, isNull);
    expect(container.read(playbackControllerProvider).isPlaying, false);
  });
}

class _MockAudioBackend implements AudioBackend {
  @override
  Future<void> play(SoundscapeTrack track) async {}
  @override
  Future<void> pause() async {}
  @override
  Future<void> stop() async {}
}
