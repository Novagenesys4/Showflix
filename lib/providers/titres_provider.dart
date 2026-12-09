import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/text_utils.dart';
import '../data/models/titre.dart';
import 'app_providers.dart';
import 'auth_provider.dart';

final titresProvider = AsyncNotifierProvider<TitresNotifier, List<Titre>>(
  TitresNotifier.new,
);

class TitresNotifier extends AsyncNotifier<List<Titre>> {
  @override
  Future<List<Titre>> build() async {
    final userId = ref.watch(authProvider)?.id;
    if (userId == null) return const [];
    if (ref.read(supabaseClientProvider) != null) {
      await ref.read(friendRepositoryProvider).getFriends(userId);
      await ref.read(supabaseSyncServiceProvider).syncUser(userId);
    }
    final repository = ref.read(titreRepositoryProvider);
    return repository.getAll(userId);
  }

  Future<Titre> add(Titre titre) async {
    final user = ref.read(authProvider);
    if (user?.id == null) {
      throw StateError('Aucun utilisateur connecté.');
    }
    final created = await ref
        .read(titreRepositoryProvider)
        .insert(
          Titre(
            userId: user!.id!,
            nom: titre.nom,
            type: titre.type,
            genres: titre.genres,
            annee: titre.annee,
            duree: titre.duree,
            plateforme: titre.plateforme,
            realisateur: titre.realisateur,
            acteurs: titre.acteurs,
            synopsis: titre.synopsis,
            saison: titre.saison,
            episode: titre.episode,
            vu: titre.vu,
            note: titre.note,
            dateVisionnage: titre.dateVisionnage,
            imagePath: titre.imagePath,
            tmdbId: titre.tmdbId,
            dateAjout: DateTime.now(),
          ),
        );
    final currentTitles = state.value;
    if (currentTitles == null) {
      await _reload();
    } else {
      state = AsyncData(
        [...currentTitles.where((item) => item.id != created.id), created]
          ..sort((a, b) => b.dateAjout.compareTo(a.dateAjout)),
      );
    }
    return created;
  }

  Future<void> updateTitre(Titre titre) async {
    await ref.read(titreRepositoryProvider).update(titre);
    await _reload();
  }

  Future<void> delete(Titre titre) async {
    if (titre.id == null) return;
    await ref.read(titreRepositoryProvider).delete(titre.id!, titre.userId);
    await _reload();
  }

  Future<Titre> toggleSeen(Titre titre) async {
    final updated = titre.vu
        ? titre.copyWith(vu: false, note: null, dateVisionnage: null)
        : titre.copyWith(
            vu: true,
            dateVisionnage: titre.dateVisionnage ?? DateTime.now(),
          );
    await updateTitre(updated);
    return updated;
  }

  Future<Titre> setNote(Titre titre, double? note) async {
    final updated = titre.copyWith(
      note: note,
      vu: note != null ? true : titre.vu,
      dateVisionnage: note != null
          ? (titre.dateVisionnage ?? DateTime.now())
          : titre.dateVisionnage,
    );
    await updateTitre(updated);
    return updated;
  }

  Future<bool> importTitre(Titre source) async {
    final user = ref.read(authProvider);
    if (user?.id == null) {
      throw StateError('Aucun utilisateur connecté.');
    }
    final imported = await ref
        .read(titreRepositoryProvider)
        .importTitre(source, user!.id!);
    if (imported) await _reload();
    return imported;
  }

  Future<void> refresh() async {
    final user = ref.read(authProvider);
    if (user?.id == null) {
      state = const AsyncData([]);
      return;
    }
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(titreRepositoryProvider).getAll(user!.id!),
    );
  }

  Future<void> _reload() async {
    final user = ref.read(authProvider);
    if (user?.id == null) {
      state = const AsyncData([]);
      return;
    }
    final items = await ref.read(titreRepositoryProvider).getAll(user!.id!);
    state = AsyncData(items);
  }
}

enum TitreSort {
  added("Ordre d'ajout"),
  alpha('Alphabétique (A–Z)'),
  rating('Meilleure note'),
  year('Année de sortie');

  const TitreSort(this.label);
  final String label;
}

@immutable
class TitreQuery {
  const TitreQuery({
    this.seen = false,
    this.search = '',
    this.genres = const {},
    this.sort = TitreSort.added,
  });

  final bool seen;
  final String search;
  final Set<String> genres;
  final TitreSort sort;

  int get activeFilterCount => genres.length;

  TitreQuery copyWith({
    bool? seen,
    String? search,
    Set<String>? genres,
    TitreSort? sort,
  }) {
    return TitreQuery(
      seen: seen ?? this.seen,
      search: search ?? this.search,
      genres: genres ?? this.genres,
      sort: sort ?? this.sort,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TitreQuery &&
        other.seen == seen &&
        other.search == search &&
        setEquals(other.genres, genres) &&
        other.sort == sort;
  }

  @override
  int get hashCode => Object.hash(seen, search, Object.hashAll(genres), sort);
}

final titreQueryProvider = NotifierProvider<TitreQueryNotifier, TitreQuery>(
  TitreQueryNotifier.new,
);

/// Incrémenté après l'ajout d'un titre pour ramener la liste en haut.
///
/// La liste écoute ce signal afin d'afficher immédiatement la carte du titre
/// qui vient d'être créé, même si l'utilisateur avait défilé ou laissé une
/// recherche/un filtre actif.
final listRevealProvider = NotifierProvider<ListRevealNotifier, int>(
  ListRevealNotifier.new,
);

class ListRevealNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void reveal() => state++;
}

class TitreQueryNotifier extends Notifier<TitreQuery> {
  @override
  TitreQuery build() => const TitreQuery();

  void setSeen(bool seen) {
    state = state.copyWith(seen: seen);
  }

  /// Affiche l'onglet correspondant au titre qui vient d'être ajouté et
  /// efface la recherche et les filtres de genre, afin que sa carte soit
  /// réellement visible au retour sur la liste.
  void reveal(bool seen) {
    state = TitreQuery(seen: seen, sort: state.sort);
  }

  void setSearch(String value) {
    state = state.copyWith(search: value);
  }

  void setSort(TitreSort sort) {
    state = state.copyWith(sort: sort);
  }

  void toggleGenre(String genre) {
    final next = {...state.genres};
    if (!next.remove(genre)) next.add(genre);
    state = state.copyWith(genres: next);
  }

  void setGenres(Set<String> genres) {
    state = state.copyWith(genres: genres);
  }

  void clearGenres() {
    state = state.copyWith(genres: const {});
  }

  void resetFilters() {
    state = state.copyWith(search: '', genres: const {});
  }
}

final visibleTitresProvider = Provider<AsyncValue<List<Titre>>>((ref) {
  final query = ref.watch(titreQueryProvider);
  return ref
      .watch(titresProvider)
      .whenData((all) => applyTitreQuery(all, query));
});

final allGenresProvider = Provider<List<String>>((ref) {
  final titles = ref.watch(titresProvider).value ?? const <Titre>[];
  final genres = <String>{};
  for (final titre in titles) {
    genres.addAll(titre.genres);
  }
  final sorted = genres.toList()
    ..sort((a, b) => normalizeText(a).compareTo(normalizeText(b)));
  return sorted;
});

final seenCountProvider = Provider<int>((ref) {
  final titles = ref.watch(titresProvider).value ?? const <Titre>[];
  return titles.where((titre) => titre.vu).length;
});

final toSeeCountProvider = Provider<int>((ref) {
  final titles = ref.watch(titresProvider).value ?? const <Titre>[];
  return titles.where((titre) => !titre.vu).length;
});

List<Titre> applyTitreQuery(List<Titre> all, TitreQuery query) {
  final filtered = all.where((titre) {
    if (titre.vu != query.seen) return false;
    if (query.genres.isNotEmpty && !titre.genres.any(query.genres.contains)) {
      return false;
    }
    if (query.search.trim().isNotEmpty) {
      final haystack = [titre.nom, ...titre.genres].join(' ');
      if (!matchesQuery(haystack, query.search)) return false;
    }
    return true;
  }).toList();

  switch (query.sort) {
    case TitreSort.added:
      filtered.sort((a, b) => b.dateAjout.compareTo(a.dateAjout));
      break;
    case TitreSort.alpha:
      filtered.sort(
        (a, b) => normalizeText(a.nom).compareTo(normalizeText(b.nom)),
      );
      break;
    case TitreSort.rating:
      filtered.sort((a, b) {
        final noteA = a.note ?? -1;
        final noteB = b.note ?? -1;
        if (noteA != noteB) return noteB.compareTo(noteA);
        if (a.annee != b.annee) return b.annee.compareTo(a.annee);
        return normalizeText(a.nom).compareTo(normalizeText(b.nom));
      });
      break;
    case TitreSort.year:
      filtered.sort((a, b) {
        if (a.annee != b.annee) return b.annee.compareTo(a.annee);
        return normalizeText(a.nom).compareTo(normalizeText(b.nom));
      });
      break;
  }

  return filtered;
}
