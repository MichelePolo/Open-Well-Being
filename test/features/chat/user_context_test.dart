import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/domain/models/user_profile.dart';
import 'package:open_well_being/features/chat/user_context.dart';

void main() {
  final now = DateTime(2026, 6, 24);

  test('profilo vuoto → contesto vuoto', () {
    expect(buildUserContext(UserProfile.guest(), now: now), '');
  });

  test('solo nome → riga nome, niente altro', () {
    final c = buildUserContext(
      UserProfile.guest().copyWith(firstName: 'Marco'),
      now: now,
    );
    expect(c, contains('Marco'));
    expect(c, contains('first name'));
    expect(c, isNot(contains('Occupation')));
    expect(c, isNot(contains('agreement')));
  });

  test('pronome mappa sull\'accordo', () {
    expect(buildUserContext(UserProfile.guest().copyWith(pronoun: Pronoun.lui), now: now),
        contains('masculine'));
    expect(buildUserContext(UserProfile.guest().copyWith(pronoun: Pronoun.lei), now: now),
        contains('feminine'));
    expect(buildUserContext(UserProfile.guest().copyWith(pronoun: Pronoun.neutro), now: now),
        contains('neutral'));
  });

  test('compleanno: data presente; nota speciale solo se oggi', () {
    final notToday = buildUserContext(
      UserProfile.guest().copyWith(birthDate: DateTime(1990, 3, 12)),
      now: now,
    );
    expect(notToday, contains('12 March'));
    expect(notToday, isNot(contains('Today is their birthday')));

    final today = buildUserContext(
      UserProfile.guest().copyWith(birthDate: DateTime(1990, 6, 24)),
      now: now,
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
    );
    expect(c, contains('Anna'));
    expect(c, contains('feminine'));
    expect(c, contains('medico'));
    expect(c, contains('5 January'));
  });
}
