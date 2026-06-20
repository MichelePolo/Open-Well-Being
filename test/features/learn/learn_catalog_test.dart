import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/learn/learn_article.dart';
import 'package:open_well_being/features/learn/learn_catalog.dart';

void main() {
  test('il catalogo non è vuoto e copre tutte le categorie', () {
    expect(learnCatalog, isNotEmpty);
    for (final c in LearnCategory.values) {
      expect(learnArticles(category: c), isNotEmpty, reason: 'manca categoria $c');
    }
  });

  test('learnArticles filtra per categoria', () {
    final sleep = learnArticles(category: LearnCategory.sleep);
    expect(sleep.every((a) => a.category == LearnCategory.sleep), true);
    expect(learnArticles().length, learnCatalog.length);
  });

  test('dailySuggestion è deterministico per la stessa data', () {
    final a = dailySuggestion(DateTime(2026, 6, 20));
    final b = dailySuggestion(DateTime(2026, 6, 20));
    expect(a.id, b.id);
  });

  test('articoli con id univoci e durata positiva', () {
    final ids = learnCatalog.map((a) => a.id).toSet();
    expect(ids.length, learnCatalog.length);
    expect(learnCatalog.every((a) => a.minutes > 0), true);
  });
}
