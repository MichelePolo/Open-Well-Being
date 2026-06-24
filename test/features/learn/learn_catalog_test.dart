import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/features/learn/exercise_catalog.dart';
import 'package:open_well_being/features/learn/learn_article.dart';
import 'package:open_well_being/features/learn/learn_catalog.dart';

void main() {
  test('catalogo EN: stessi id, titoli localizzati', () {
    final it = learnArticles(lang: 'it');
    final en = learnArticles(lang: 'en');
    expect(en.length, it.length);
    expect(en.map((a) => a.id).toSet(), it.map((a) => a.id).toSet());
    final enBreath = en.firstWhere((a) => a.id == 'anx-respiro');
    expect(enBreath.title, 'Three breaths to break anxiety');
    final d = DateTime(2026, 6, 20);
    expect(dailySuggestion(d, lang: 'en').id, dailySuggestion(d, lang: 'it').id);
  });

  test('il catalogo include i 36 esercizi di mindfulness (40 contenuti totali)', () {
    expect(mindfulnessExercises.length, 36);
    expect(learnCatalog.length, 40);
    // alcuni esercizi rappresentativi devono essere presenti e ben formati
    final byId = {for (final a in learnCatalog) a.id: a};
    for (final id in ['mind-dbt-osservare', 'mind-tre-suoni', 'prod-30giorni']) {
      expect(byId.containsKey(id), true, reason: 'manca esercizio $id');
      expect(byId[id]!.body.trim(), isNotEmpty);
    }
  });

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
