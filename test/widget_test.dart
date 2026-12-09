import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:showflix/core/formatters.dart';
import 'package:showflix/core/text_utils.dart';
import 'package:showflix/data/models/titre.dart';
import 'package:showflix/providers/titres_provider.dart';

Titre _titre({
  required String nom,
  bool vu = false,
  double? note,
  int annee = 2024,
  List<String> genres = const ['Drame'],
  DateTime? dateAjout,
}) {
  return Titre(
    userId: 1,
    nom: nom,
    type: TitreType.film,
    genres: genres,
    annee: annee,
    duree: 120,
    plateforme: 'Netflix',
    vu: vu,
    note: note,
    dateAjout: dateAjout ?? DateTime(2024, 1, 1),
  );
}

void main() {
  test('formatNote affiche une décimale utile', () {
    expect(formatNote(null), '—');
    expect(formatNote(4), '4');
    expect(formatNote(4.5), '4.5');
  });

  test('formatDuration formate les heures et minutes', () {
    expect(formatDuration(45), '45m');
    expect(formatDuration(120), '2h 00m');
    expect(formatDuration(135), '2h 15m');
    expect(formatTotalDuration(0), '0m');
    expect(formatTotalDuration(5), '5m');
    expect(formatTotalDuration(466), '7h 46m');
  });

  test('normalizeText ignore les accents et la casse', () {
    expect(normalizeText('Amélie'), 'amelie');
    expect(matchesQuery('Été meurtrier', 'ete'), isTrue);
  });

  test('applyTitreQuery trie et filtre correctement', () {
    final titres = [
      _titre(nom: 'Zorro', annee: 1998, dateAjout: DateTime(2024, 1, 1)),
      _titre(
        nom: 'Amélie',
        vu: true,
        note: 5,
        annee: 2001,
        dateAjout: DateTime(2024, 2, 1),
      ),
      _titre(nom: 'Batman', annee: 2022, dateAjout: DateTime(2024, 3, 1)),
    ];

    final seeing = applyTitreQuery(
      titres,
      const TitreQuery(seen: false, sort: TitreSort.alpha),
    );
    expect(seeing.map((t) => t.nom), ['Batman', 'Zorro']);

    final seen = applyTitreQuery(
      titres,
      const TitreQuery(seen: true, sort: TitreSort.rating),
    );
    expect(seen.single.nom, 'Amélie');

    final filtered = applyTitreQuery(
      titres,
      const TitreQuery(sort: TitreSort.year, genres: {'Drame'}, search: 'bat'),
    );
    expect(filtered.single.nom, 'Batman');
  });

  test('révéler un titre ajouté réinitialise recherche et filtres', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final queryNotifier = container.read(titreQueryProvider.notifier);
    queryNotifier.setSearch('dune');
    queryNotifier.toggleGenre('Drame');
    queryNotifier.setSeen(false);

    queryNotifier.reveal(true);

    final query = container.read(titreQueryProvider);
    expect(query.seen, isTrue);
    expect(query.search, isEmpty);
    expect(query.genres, isEmpty);

    final before = container.read(listRevealProvider);
    container.read(listRevealProvider.notifier).reveal();
    expect(container.read(listRevealProvider), before + 1);
  });
}
