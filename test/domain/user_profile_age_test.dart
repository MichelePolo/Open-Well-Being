import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/domain/models/user_profile.dart';

void main() {
  UserProfile withDob(DateTime? d) =>
      UserProfile.guest().copyWith(birthDate: d);

  final now = DateTime(2026, 6, 26);

  group('ageInYears', () {
    test('null se la data di nascita è assente', () {
      expect(withDob(null).ageInYears(now), isNull);
    });

    test('compleanno già passato quest\'anno', () {
      expect(withDob(DateTime(2000, 1, 1)).ageInYears(now), 26);
    });

    test('compleanno futuro quest\'anno: un anno in meno', () {
      expect(withDob(DateTime(2000, 12, 31)).ageInYears(now), 25);
    });

    test('compleanno proprio oggi conta', () {
      expect(withDob(DateTime(2008, 6, 26)).ageInYears(now), 18);
    });
  });

  group('isAdultOn', () {
    test('età ignota ⇒ NON adulto (fail-safe)', () {
      expect(withDob(null).isAdultOn(now), isFalse);
    });

    test('18 compiuti oggi ⇒ adulto', () {
      expect(withDob(DateTime(2008, 6, 26)).isAdultOn(now), isTrue);
    });

    test('18 fra un giorno ⇒ NON adulto', () {
      expect(withDob(DateTime(2008, 6, 27)).isAdultOn(now), isFalse);
    });

    test('minorenne ⇒ NON adulto', () {
      expect(withDob(DateTime(2015, 1, 1)).isAdultOn(now), isFalse);
    });

    test('adulto pieno ⇒ adulto', () {
      expect(withDob(DateTime(1990, 1, 1)).isAdultOn(now), isTrue);
    });
  });
}
