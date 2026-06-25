import '../../domain/models/user_profile.dart';

const List<String> _months = [
  '', 'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// Costruisce il blocco da anteporre al system prompt di Eliza:
/// 1) una DIRETTIVA DI LINGUA forte ed esplicita (sempre presente) — risolve il
///    fatto che il modello piccolo, con prompt tutto in inglese, talvolta
///    rispondeva in inglese anche a messaggi italiani;
/// 2) il CONTESTO UTENTE coi soli campi presenti nel profilo.
/// In inglese (coerente col system prompt); i valori sono le parole dell'utente.
/// [now] iniettabile per testare il caso "oggi è il compleanno".
/// [languageCode] è la lingua dell'app ('it'/'en') in cui Eliza DEVE rispondere.
String buildUserContext(
  UserProfile p, {
  required DateTime now,
  required String languageCode,
}) {
  final lang = languageCode == 'it' ? 'Italian (italiano)' : 'English';
  final langDirective =
      'LANGUAGE (critical): the user is writing in $lang. You MUST always reply '
      'ONLY in $lang, even though these instructions are written in English. '
      'Never switch to another language.';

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

  final ctx = lines.isEmpty
      ? ''
      : '\n\nUSER CONTEXT (the person you are talking to). '
          'Use it naturally; do not list it back.\n${lines.join('\n')}';
  return '\n\n$langDirective$ctx\n';
}
