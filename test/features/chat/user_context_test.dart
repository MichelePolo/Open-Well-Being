import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/domain/models/user_profile.dart';
import 'package:open_well_being/features/chat/user_context.dart';

void main() {
  final now = DateTime(2026, 6, 24);

  test('direttiva di lingua sempre presente (anche senza dati profilo)', () {
    final it = buildUserContext(UserProfile.guest(), now: now, languageCode: 'it');
    expect(it, contains('Italian'));
    expect(it, isNot(contains('USER CONTEXT'))); // nessun dato profilo
    final en = buildUserContext(UserProfile.guest(), now: now, languageCode: 'en');
    expect(en, contains('English'));
    expect(en, isNot(contains('Italian')));
  });

  test('solo nome → riga nome + direttiva lingua', () {
    final c = buildUserContext(
      UserProfile.guest().copyWith(firstName: 'Marco'),
      now: now,
      languageCode: 'it',
    );
    expect(c, contains('Marco'));
    expect(c, contains('first name'));
    expect(c, contains('Italian'));
    expect(c, isNot(contains('Occupation')));
    expect(c, isNot(contains('agreement')));
  });

  test('pronome mappa sull\'accordo', () {
    expect(
        buildUserContext(UserProfile.guest().copyWith(pronoun: Pronoun.lui),
            now: now, languageCode: 'it'),
        contains('masculine'));
    expect(
        buildUserContext(UserProfile.guest().copyWith(pronoun: Pronoun.lei),
            now: now, languageCode: 'it'),
        contains('feminine'));
    expect(
        buildUserContext(UserProfile.guest().copyWith(pronoun: Pronoun.neutro),
            now: now, languageCode: 'it'),
        contains('neutral'));
  });

  test('compleanno: data presente; nota speciale solo se oggi', () {
    final notToday = buildUserContext(
      UserProfile.guest().copyWith(birthDate: DateTime(1990, 3, 12)),
      now: now,
      languageCode: 'it',
    );
    expect(notToday, contains('12 March'));
    expect(notToday, isNot(contains('Today is their birthday')));

    final today = buildUserContext(
      UserProfile.guest().copyWith(birthDate: DateTime(1990, 6, 24)),
      now: now,
      languageCode: 'it',
    );
    expect(today, contains('Today is their birthday'));
  });

  test('profilo completo → tutte le righe', () {
    final c = buildUserContext(
      UserProfile.guest().copyWith(
        firstName: 'Anna',
        pronoun: Pronoun.lei,
        occupation: 'medico',
        birthDate: DateTime(1992, 1, 5),
      ),
      now: now,
      languageCode: 'it',
    );
    expect(c, contains('Anna'));
    expect(c, contains('feminine'));
    expect(c, contains('medico'));
    expect(c, contains('5 January'));
  });
}
