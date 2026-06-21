import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/chat/phone_dialer.dart';

void main() {
  test('telUri ripulisce spazi/separatori e mantiene il +', () {
    expect(telUri('06 7720 8977').scheme, 'tel');
    expect(telUri('06 7720 8977').path, '0677208977');
    expect(telUri('+39 02-1234567').path, '+39021234567');
    expect(telUri('112').path, '112');
  });
}
