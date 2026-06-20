import 'package:hive/hive.dart';

import '../security/encryption_key_provider.dart';

const String moodBoxName = 'mood_logs';
const String habitBoxName = 'habit_tracker';
const String profileBoxName = 'user_profile';

class LocalDatabase {
  LocalDatabase(this._keyProvider);
  final EncryptionKeyProvider _keyProvider;

  late final HiveAesCipher _cipher;
  final Map<String, Box<String>> _open = {};

  Future<void> init() async {
    final key = await _keyProvider.getOrCreateKey();
    _cipher = HiveAesCipher(key);
  }

  Future<Box<String>> openEncryptedBox(String name) async {
    final existing = _open[name];
    if (existing != null) return existing;
    final box = await Hive.openBox<String>(name, encryptionCipher: _cipher);
    _open[name] = box;
    return box;
  }
}
