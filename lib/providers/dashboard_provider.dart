import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_palette.dart';
import '../data/models/titre.dart';
import 'titres_provider.dart';

@immutable
class GenreStat {
  const GenreStat({
    required this.genre,
    required this.count,
    required this.percentage,
    required this.color,
  });

  final String genre;
  final int count;
  final double percentage;
  final Color color;
}

@immutable
class DashboardData {
  const DashboardData({
    required this.totalCount,
    required this.seenCount,
    required this.toSeeCount,
    required this.averageNote,
    required this.watchedMinutes,
    required this.remainingMinutes,
    required this.genres,
    required this.series,
    required this.recentlySeen,
  });

  final int totalCount;
  final int seenCount;
  final int toSeeCount;
  final double? averageNote;
  final int watchedMinutes;
  final int remainingMinutes;
  final List<GenreStat> genres;
  final List<Titre> series;
  final List<Titre> recentlySeen;
}

final dashboardProvider = Provider<AsyncValue<DashboardData>>((ref) {
  return ref.watch(titresProvider).whenData(_buildDashboard);
});

DashboardData _buildDashboard(List<Titre> titles) {
  final seen = titles.where((titre) => titre.vu).toList();
  final toSee = titles.where((titre) => !titre.vu).toList();

  final rated = seen.where((titre) => titre.note != null).toList();
  final averageNote = rated.isEmpty
      ? null
      : rated.fold<double>(0, (sum, titre) => sum + titre.note!) / rated.length;

  final watchedMinutes = seen.fold<int>(0, (sum, titre) => sum + titre.duree);
  final remainingMinutes = toSee.fold<int>(
    0,
    (sum, titre) => sum + titre.duree,
  );

  final genreCounts = <String, int>{};
  for (final titre in titles) {
    for (final genre in titre.genres) {
      genreCounts[genre] = (genreCounts[genre] ?? 0) + 1;
    }
  }
  final genreTotal = genreCounts.values.fold<int>(
    0,
    (sum, count) => sum + count,
  );
  final sortedGenres = genreCounts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final genreStats = <GenreStat>[
    for (var index = 0; index < sortedGenres.length && index < 6; index++)
      GenreStat(
        genre: sortedGenres[index].key,
        count: sortedGenres[index].value,
        percentage: genreTotal == 0
            ? 0
            : sortedGenres[index].value / genreTotal * 100,
        color: BrandColors.genreColors[index % BrandColors.genreColors.length],
      ),
  ];

  final series = titles.where((titre) => titre.isSerie).toList()
    ..sort((a, b) => b.dateAjout.compareTo(a.dateAjout));

  final recentlySeen =
      seen.where((titre) => titre.dateVisionnage != null).toList()
        ..sort((a, b) => b.dateVisionnage!.compareTo(a.dateVisionnage!));

  return DashboardData(
    totalCount: titles.length,
    seenCount: seen.length,
    toSeeCount: toSee.length,
    averageNote: averageNote,
    watchedMinutes: watchedMinutes,
    remainingMinutes: remainingMinutes,
    genres: genreStats,
    series: series.take(4).toList(),
    recentlySeen: recentlySeen.take(4).toList(),
  );
}
