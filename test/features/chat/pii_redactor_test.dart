import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/chat/pii_redactor.dart';

void main() {
  test('redige email e telefono, lascia il resto', () {
    expect(redactPii('scrivimi a mario.rossi@test.it'), contains('[email]'));
    expect(redactPii('scrivimi a mario.rossi@test.it'), isNot(contains('@test.it')));
    expect(redactPii('chiamami al 333 123 4567'), contains('[telefono]'));
    expect(redactPii('chiamami al +39 02 1234567'), contains('[telefono]'));
    expect(redactPii('oggi mi sento giù'), 'oggi mi sento giù');
  });

  test('non altera i segnali di crisi (privi di cifre)', () {
    expect(redactPii('non ce la faccio più a vivere'),
        'non ce la faccio più a vivere');
  });
}
