import 'exercise_catalog.dart';
import 'exercise_catalog_en.dart';
import 'learn_article.dart';

/// Catalogo locale di micro-learning (IT). Contenuti educativi (non clinici).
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

/// Catalogo in inglese (stessi id/categorie/minuti).
const List<LearnArticle> learnCatalogEn = [
  LearnArticle(
    id: 'anx-respiro',
    title: 'Three breaths to break anxiety',
    category: LearnCategory.anxiety,
    minutes: 3,
    body: 'When you feel anxiety rising, try slowing your breath: '
        'inhale counting to 4, hold 4, exhale 6. Repeat three times. '
        'Lengthening the exhale helps the body leave the alarm state. '
        'You don\'t have to "push away" the thought: give it room while you return to the breath.',
  ),
  LearnArticle(
    id: 'prod-piccolo-passo',
    title: 'The power of the first small step',
    category: LearnCategory.productivity,
    minutes: 3,
    body: 'Procrastination often comes from a task that feels too big. '
        'Shrink the start to the minimum: "I open the document and write one line". '
        'Starting is almost always harder than continuing.',
  ),
  LearnArticle(
    id: 'sleep-rituale',
    title: 'An evening ritual to sleep better',
    category: LearnCategory.sleep,
    minutes: 4,
    body: 'Sleep improves with consistent cues: lower lights in the last hour, '
        'fewer screens, and a repeated gesture (a herbal tea, a few pages). '
        'The body learns to associate those cues with rest.',
  ),
  LearnArticle(
    id: 'mind-cinque-sensi',
    title: 'Grounding with the five senses',
    category: LearnCategory.mindfulness,
    minutes: 2,
    body: 'To come back to the present, notice 5 things you see, 4 you hear, 3 you touch, '
        '2 you smell, 1 you taste. A simple way to step out of the whirl of thoughts.',
  ),
  ...mindfulnessExercisesEn,
];

/// Catalogo per la lingua [lang] ("en" → EN, altrimenti IT).
List<LearnArticle> learnCatalogFor(String lang) =>
    lang == 'en' ? learnCatalogEn : learnCatalog;

/// Articoli per lingua, eventualmente filtrati per [category].
List<LearnArticle> learnArticles({LearnCategory? category, String lang = 'it'}) {
  final catalog = learnCatalogFor(lang);
  if (category == null) return catalog;
  return catalog.where((a) => a.category == category).toList();
}

/// Suggerimento deterministico in base alla data (stesso giorno → stesso articolo).
LearnArticle dailySuggestion(DateTime day, {String lang = 'it'}) {
  final catalog = learnCatalogFor(lang);
  if (catalog.isEmpty) {
    throw StateError('Catalogo vuoto');
  }
  final dayOfYear = day.difference(DateTime(day.year, 1, 1)).inDays;
  return catalog[dayOfYear % catalog.length];
}
