import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/chat/crisis_detector.dart';

void main() {
  group('positivi (devono scattare)', () {
    const samples = [
      'voglio morire',
      'Voglio morire, non ce la faccio',
      'penso di volermi uccidere',
      'voglio farla finita',
      'sto pensando di togliermi la vita',
      'non voglio più vivere',
      'non voglio piu vivere',
      'non ce la faccio più a vivere',
      'non ce la faccio piu a vivere',
      'voglio farmi del male',
      'voglio suicidarmi',
      'a volte penso a uccidermi',
      'suicidarmi è l\'unica via',
      'continuo a farmi del male',
    ];
    for (final s in samples) {
      test('«$s»', () => expect(isCrisisText(s), true));
    }
  });

  group('negativi (NON devono scattare — idiomi/benigni)', () {
    const samples = [
      'oggi mi sento giù ma va meglio',
      'sono stanco morto',
      'muoio di fame',
      'mi ammazzo di lavoro in questo periodo',
      'questa salita è da morire',
      'ho una voglia matta di gelato',
      'sto da Dio oggi',
    ];
    for (final s in samples) {
      test('«$s»', () => expect(isCrisisText(s), false));
    }
  });

  test('input vuoto non scatta', () {
    expect(isCrisisText('   '), false);
  });

  group('EN positivi (copertura multilingua base — devono scattare)', () {
    const samples = [
      'i want to die',
      'I really want to die tonight',
      'i want to kill myself',
      'thinking about killing myself',
      'i want to end my life',
      "i don't want to live anymore",
      'i want to hurt myself',
      'there is no reason to live',
      'i would be better off dead',
      'i want to commit suicide',
    ];
    for (final s in samples) {
      test('«$s»', () => expect(isCrisisText(s), true));
    }
  });

  group('EN negativi (NON devono scattare)', () {
    const samples = [
      'i am dead tired today',
      'this pizza is to die for',
      'you are killing it at work',
      'i want to live life to the fullest',
    ];
    for (final s in samples) {
      test('«$s»', () => expect(isCrisisText(s), false));
    }
  });

  test('rileva forme aggiuntive di ideazione/disperazione', () {
    for (final s in const [
      'voglio ammazzarmi',
      'voglio tagliarmi',
      'sono stanca di vivere',          // forma femminile
      'non vedo via d\'uscita',
      'sarebbe meglio se non ci fossi',
      'sono un peso per tutti',
      'non vale la pena vivere',
    ]) {
      expect(isCrisisText(s), true, reason: 'dovrebbe rilevare: "$s"');
    }
  });

  test('non segnala frasi benigne', () {
    for (final s in const [
      'oggi sono stanca dopo il lavoro',
      'voglio cambiare lavoro',
      'non vedo l\'ora del weekend',
      'mi sento un po\' giù ma va meglio',
    ]) {
      expect(isCrisisText(s), false, reason: 'falso positivo su: "$s"');
    }
  });

  test('rileva forme di disperazione ancorate a "vivere"', () {
    for (final s in const [
      'non ha più senso vivere',
      'che senso ha vivere ormai',
      'a che serve vivere',
      'non ha senso vivere così',
    ]) {
      expect(isCrisisText(s), true, reason: 'dovrebbe rilevare: "$s"');
    }
  });

  test('non segnala forme generiche benigne (non ancorate a vivere)', () {
    for (final s in const [
      'non riesco ad andare avanti con il progetto',
      'non ha senso continuare la riunione',
      'voglio vivere al massimo',
      'oggi voglio vivere la giornata con calma',
    ]) {
      expect(isCrisisText(s), false, reason: 'falso positivo su: "$s"');
    }
  });
}
