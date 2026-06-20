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
}
