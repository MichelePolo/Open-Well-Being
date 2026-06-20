import 'dart:convert';

import 'package:hive/hive.dart';

import 'secure_key_store.dart';

class EncryptionKeyProvider {
  EncryptionKeyProvider(this._store);
  final SecureKeyStore _store;

  static const String _keyName = 'owb_hive_aes_key';

  /// Restituisce la chiave AES-256 (32 byte), creandola e persistendola
  /// in secure storage alla prima chiamata.
  Future<List<int>> getOrCreateKey() async {
    final existing = await _store.read(_keyName);
    if (existing != null) {
      return base64Decode(existing);
    }
    final key = Hive.generateSecureKey(); // 32 byte
    await _store.write(_keyName, base64Encode(key));
    return key;
  }
}
