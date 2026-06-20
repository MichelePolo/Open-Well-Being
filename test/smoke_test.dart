import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/data/mood_repository.dart';
import 'package:open_well_being/main.dart';

void main() {
  late Directory tmp;
  late Box<String> box;
  late MoodRepository repo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_smoke');
    Hive.init(tmp.path);
    box = await Hive.openBox<String>('mood_logs');
    repo = MoodRepository(box);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  testWidgets('app costruisce senza eccezioni', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        appStartProvider.overrideWith((ref) async => true),
        moodRepositoryProvider.overrideWithValue(repo),
      ],
      child: const OpenWellBeingApp(),
    ));
    await tester.pump();
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
