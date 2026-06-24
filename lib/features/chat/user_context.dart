import '../../domain/models/user_profile.dart';

const List<String> _months = [
  '', 'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// Costruisce il blocco di CONTESTO UTENTE da anteporre al system prompt di Eliza.
/// Include SOLO i campi presenti nel profilo. Stringa vuota se non c'è nulla.
/// In inglese (coerente col system prompt); i valori sono le parole dell'utente.
/// [now] iniettabile per testare il caso "oggi è il compleanno".
String buildUserContext(UserProfile p, {required DateTime now}) {
  final lines = <String>[];

  final name = p.firstName?.trim();
  if (name != null && name.isNotEmpty) {
    lines.add('- Name: $name — address them by their first name.');
  }

  switch (p.pronoun) {
    case Pronoun.lui:
      lines.add('- Grammatical agreement: masculine (e.g. Italian "sei stanco").');
    case Pronoun.lei:
      lines.add('- Grammatical agreement: feminine (e.g. Italian "sei stanca").');
    case Pronoun.neutro:
      lines.add('- Use gender-neutral, inclusive language; avoid gendered word endings.');
    case Pronoun.nonSpecificato:
      break;
  }

  final occ = p.occupation?.trim();
  if (occ != null && occ.isNotEmpty) {
    lines.add('- Occupation: $occ.');
  }

  final b = p.birthDate;
  if (b != null) {
    final month = (b.month >= 1 && b.month <= 12) ? _months[b.month] : '${b.month}';
    final isToday = now.month == b.month && now.day == b.day;
    lines.add(
      '- Birthday: ${b.day} $month.'
      '${isToday ? ' Today is their birthday — you may warmly wish them well.' : ''}',
    );
  }

  if (lines.isEmpty) return '';
  return '\n\nUSER CONTEXT (the person you are talking to). '
      'Use it naturally; do not list it back.\n${lines.join('\n')}\n';
}
