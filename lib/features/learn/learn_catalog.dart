import 'exercise_catalog.dart';
import 'learn_article.dart';

/// Catalogo locale di micro-learning. Contenuti educativi (non clinici).
/// I primi 4 articoli sono il set introduttivo; seguono i 36 esercizi di
/// mindfulness (vedi [mindfulnessExercises] e `docs/Mindfullness.md`).
const List<LearnArticle> learnCatalog = [
  LearnArticle(
    id: 'anx-respiro',
    title: 'Tre respiri per spezzare l\'ansia',
    category: LearnCategory.anxiety,
    minutes: 3,
    body: 'Quando senti l\'ansia salire, prova a rallentare il respiro: '
        'inspira contando fino a 4, trattieni 4, espira 6. Ripeti tre volte. '
        'Allungare l\'espirazione aiuta il corpo a uscire dallo stato di allerta. '
        'Non devi "scacciare" il pensiero: dagli spazio mentre torni al respiro.',
  ),
  LearnArticle(
    id: 'prod-piccolo-passo',
    title: 'Il potere del primo piccolo passo',
    category: LearnCategory.productivity,
    minutes: 3,
    body: 'La procrastinazione spesso nasce da un compito percepito come troppo grande. '
        'Riduci l\'inizio al minimo: "apro il documento e scrivo una riga". '
        'Iniziare è quasi sempre più difficile che continuare.',
  ),
  LearnArticle(
    id: 'sleep-rituale',
    title: 'Un rituale serale per dormire meglio',
    category: LearnCategory.sleep,
    minutes: 4,
    body: 'Il sonno migliora con segnali costanti: luci più basse nell\'ultima ora, '
        'meno schermi, e un gesto ripetuto (una tisana, qualche pagina). '
        'Il corpo impara ad associare quei segnali al riposo.',
  ),
  LearnArticle(
    id: 'mind-cinque-sensi',
    title: 'Ancorarsi con i cinque sensi',
    category: LearnCategory.mindfulness,
    minutes: 2,
    body: 'Per tornare al presente, nota 5 cose che vedi, 4 che senti, 3 che tocchi, '
        '2 che odori, 1 che gusti. È un modo semplice per uscire dal vortice dei pensieri.',
  ),
  // 36 esercizi di mindfulness (file dedicato).
  ...mindfulnessExercises,
];

/// Articoli, eventualmente filtrati per [category].
List<LearnArticle> learnArticles({LearnCategory? category}) {
  if (category == null) return learnCatalog;
  return learnCatalog.where((a) => a.category == category).toList();
}

/// Suggerimento deterministico in base alla data (stesso giorno → stesso articolo).
LearnArticle dailySuggestion(DateTime day, {List<LearnArticle> catalog = learnCatalog}) {
  if (catalog.isEmpty) {
    throw StateError('Catalogo vuoto');
  }
  final dayOfYear = day.difference(DateTime(day.year, 1, 1)).inDays;
  return catalog[dayOfYear % catalog.length];
}
