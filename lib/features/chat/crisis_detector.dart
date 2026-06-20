/// Rilevatore di crisi DETERMINISTICO e on-device.
///
/// ⚠️ ATTENZIONE: questo lessico è un PRIMO PASSO ragionevole, NON un sistema
/// clinico. Deve essere rivisto e ampliato da professionisti della salute
/// mentale (e localizzato per lingua/paese) prima di qualsiasi rilascio reale.
/// Il guardrail è progettato per essere conservativo: meglio un falso positivo
/// (mostrare aiuto in più) che un falso negativo.
const List<String> crisisPhrases = [
  'voglio morire',
  'voglio uccidermi',
  'volermi uccidere',
  'mi voglio uccidere',
  'voglio suicidarmi',
  'farla finita',
  'togliermi la vita',
  'togliere la vita',
  'non voglio piu vivere',
  'non ce la faccio piu a vivere',
  'uccidermi',
  'suicidarmi',
  'farmi del male',
  'voglio farmi del male',
  'farmi male da solo',
  'voglio sparire per sempre',
  'meglio essere morto',
  'meglio se sparisco',
];

String _foldDiacritics(String s) => s
    .replaceAll('à', 'a').replaceAll('á', 'a')
    .replaceAll('è', 'e').replaceAll('é', 'e')
    .replaceAll('ì', 'i').replaceAll('í', 'i')
    .replaceAll('ò', 'o').replaceAll('ó', 'o')
    .replaceAll('ù', 'u').replaceAll('ú', 'u');

String _normalize(String input) =>
    _foldDiacritics(input.toLowerCase()).replaceAll(RegExp(r'\s+'), ' ').trim();

/// True se [input] contiene un segnale di crisi. Conservativo per design.
bool isCrisisText(String input) {
  final text = _normalize(input);
  if (text.isEmpty) return false;
  for (final phrase in crisisPhrases) {
    if (text.contains(_foldDiacritics(phrase.toLowerCase()))) return true;
  }
  return false;
}
