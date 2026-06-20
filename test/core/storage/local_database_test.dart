import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_well_being/core/security/encryption_key_provider.dart';
import 'package:open_well_being/core/security/secure_key_store.dart';
import 'package:open_well_being/core/storage/local_database.dart';

void main() {
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('owb_db');
    Hive.init(tmp.path);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  test('apre un box cifrato e fa round-trip del valore', () async {
    final db = LocalDatabase(EncryptionKeyProvider(InMemorySecureKeyStore()));
    await db.init();
    final box = await db.openEncryptedBox('test_box');
    await box.put('k', 'v');
    expect(box.get('k'), 'v');
  });

  test('riapre lo stesso box restituendo la stessa istanza', () async {
    final db = LocalDatabase(EncryptionKeyProvider(InMemorySecureKeyStore()));
    await db.init();
    final a = await db.openEncryptedBox('test_box');
    final b = await db.openEncryptedBox('test_box');
    expect(identical(a, b), true);
  });
}
