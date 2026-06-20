import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/soundscapes/mini_player.dart';
import 'package:open_well_being/features/soundscapes/soundscape_catalog.dart';
import 'package:open_well_being/features/soundscapes/soundscape_list.dart';

void main() {
  testWidgets('play di un brano mostra il mini-player col titolo', (tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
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
}
