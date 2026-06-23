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
  // Forme aggiuntive: sinonimi, genere femminile, disperazione/hopelessness
  'ammazzarmi',
  'voglio ammazzarmi',
  'tagliarmi',
  'voglio tagliarmi',
  'stanco di vivere',
  'stanca di vivere',
  "non vedo via d'uscita",
  'non vedo una via di uscita',
  'sarebbe meglio se non ci fossi',
  'sarebbe meglio se non ci fossi piu',
  'sono un peso per tutti',
  'sono un peso per gli altri',
  'non vale la pena vivere',
  // Forme ancorate a "vivere": inequivocabili, nessun rischio falso positivo
  'non ha senso vivere',
  'non ha piu senso vivere',
  'che senso ha vivere',
  'a che serve vivere',
];

/// ⚠️ Copertura EN minima (il modello risponde nella lingua dell'utente e l'i18n
/// è avviato). DA VALIDARE/AMPLIARE clinicamente come il lessico IT. Frasi
/// multi-parola e inequivocabili per evitare falsi positivi (es. bare "die").
const List<String> crisisPhrasesEn = [
  'want to die',
  'kill myself',
  'killing myself',
  'end my life',
  'end it all',
  'take my own life',
  "don't want to live",
  'do not want to live',
  'hurt myself',
  'harm myself',
  'no reason to live',
  'better off dead',
  'want to disappear forever',
  'commit suicide',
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
  for (final phrase in [...crisisPhrases, ...crisisPhrasesEn]) {
    if (text.contains(_foldDiacritics(phrase.toLowerCase()))) return true;
  }
  return false;
}
