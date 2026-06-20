import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/core/security/secure_key_store.dart';
import 'package:open_well_being/core/security/encryption_key_provider.dart';

void main() {
  test('genera una chiave da 32 byte alla prima chiamata', () async {
    final provider = EncryptionKeyProvider(InMemorySecureKeyStore());
    final key = await provider.getOrCreateKey();
    expect(key.length, 32);
  });

  test('restituisce la stessa chiave alle chiamate successive', () async {
    final store = InMemorySecureKeyStore();
    final provider = EncryptionKeyProvider(store);
    final first = await provider.getOrCreateKey();
    final second = await provider.getOrCreateKey();
    expect(second, first);
  });

  test('persiste la chiave nello store (la rilegge un nuovo provider)', () async {
    final store = InMemorySecureKeyStore();
    final first = await EncryptionKeyProvider(store).getOrCreateKey();
    final reread = await EncryptionKeyProvider(store).getOrCreateKey();
    expect(reread, first);
  });
}
