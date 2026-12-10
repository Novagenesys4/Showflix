import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/formatters.dart';
import '../../data/models/titre.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/titres_provider.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/poster_image.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/star_rating.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final dashboardAsync = ref.watch(dashboardProvider);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => ref.read(titresProvider.notifier).refresh(),
          child: dashboardAsync.when(
            loading: () => const _DashboardLoading(),
            error: (_, __) => ListView(
              children: [
                const SizedBox(height: 120),
                EmptyState(
                  icon: Icons.insights_outlined,
                  title: 'Statistiques indisponibles',
                  message: 'Impossible de calculer vos statistiques.',
                  actionLabel: 'Réessayer',
                  actionIcon: Icons.refresh_rounded,
                  onAction: () => ref.invalidate(titresProvider),
                ),
              ],
            ),
            data: (data) {
              if (data.totalCount == 0) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 110),
                  children: [
                    const _DashboardHeading(),
                    const SizedBox(height: 20),
                    EmptyState(
                      icon: Icons.insights_outlined,
                      title: 'Pas encore de statistiques',
                      message:
                          'Ajoutez vos premiers films et séries pour voir vos '
                          'genres préférés, votre temps de visionnage et vos notes.',
                      actionLabel: 'Ajouter un titre',
                      onAction: () => context.push('/titre/ajouter'),
                    ),
                  ],
                );
              }

              return ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 110),
                children: [
                  const _DashboardHeading(),
                  const SizedBox(height: 12),
                  _StatsGrid(data: data),
                  _GenreChartCard(data: data),
                  if (data.series.isNotEmpty) ...[
                    SectionHeader(
                      title: 'Séries en cours',
                      trailing: 'Saison & Épisode',
                      padding: const EdgeInsets.only(top: 14, bottom: 8),
                      onTrailingTap: () {
                        ref.read(titreQueryProvider.notifier).setSeen(false);
                        context.go('/accueil');
                      },
                    ),
                    _SeriesRow(series: data.series),
                  ],
                  if (data.recentlySeen.isNotEmpty) ...[
                    SectionHeader(title: 'Vus récemment'),
                    for (final titre in data.recentlySeen)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _RecentTile(titre: titre),
                      ),
                  ],
                  const SizedBox(height: 8),
                  _TimeSummary(data: data),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DashboardHeading extends StatelessWidget {
  const _DashboardHeading();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Row(
      children: [
        SurfaceIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: 'Retour à la liste',
          onPressed: () => context.go('/accueil'),
        ),
        Expanded(
          child: Text(
            'Tableau de bord',
            textAlign: TextAlign.center,
            style: GoogleFonts.anton(fontSize: 16, color: palette.onSurface),
          ),
        ),
        const NotificationBell(),
        const SizedBox(width: 8),
        SurfaceIconButton(
          icon: Icons.add_rounded,
          tooltip: 'Ajouter un titre',
          onPressed: () => context.push('/titre/ajouter'),
        ),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Déjà vus',
                value: '${data.seenCount}',
                subtitle: 'sur ${data.totalCount} titres',
                icon: Icons.done_all_rounded,
                accent: palette.primary,
                compact: true,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatCard(
                label: 'Note moyenne',
                value: data.averageNote == null
                    ? '—'
                    : formatNote(data.averageNote),
                subtitle: 'sur 5 étoiles',
                icon: Icons.star_rounded,
                accent: palette.star,
                compact: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Temps visionné',
                value: formatTotalDuration(data.watchedMinutes),
                subtitle: 'de films et séries',
                icon: Icons.schedule_rounded,
                accent: palette.primary,
                compact: true,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatCard(
                label: 'À voir',
                value: formatTotalDuration(data.remainingMinutes),
                subtitle: '${data.toSeeCount} titre(s) en attente',
                icon: Icons.hourglass_bottom_rounded,
                accent: palette.star,
                compact: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GenreChartCard extends StatelessWidget {
  const _GenreChartCard({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final topGenre = data.genres.isEmpty ? null : data.genres.first;

    return SectionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Répartition par genre',
                  style: GoogleFonts.anton(
                    fontSize: 20,
                    color: palette.onSurface,
                  ),
                ),
              ),
              Text(
                '${data.totalCount} titres',
                style: GoogleFonts.oswald(
                  fontSize: 10.5,
                  color: palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (topGenre == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: Text(
                  'Ajoutez des genres à vos titres pour voir la répartition.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.oswald(
                    fontSize: 12,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            Row(
              children: [
                SizedBox(
                  width: 116,
                  height: 116,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 34,
                          startDegreeOffset: -90,
                          borderData: FlBorderData(show: false),
                          sections: [
                            for (final genre in data.genres)
                              PieChartSectionData(
                                value: genre.count.toDouble(),
                                color: genre.color,
                                radius: 16,
                                showTitle: false,
                              ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${topGenre.percentage.toStringAsFixed(0)}%',
                            style: GoogleFonts.anton(
                              fontSize: 17,
                              height: 1,
                              color: palette.onSurface,
                            ),
                          ),
                          SizedBox(
                            width: 64,
                            child: Text(
                              topGenre.genre,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.oswald(
                                fontSize: 9.5,
                                color: palette.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    children: [
                      for (final genre in data.genres.take(4))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: genre.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  genre.genre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.oswald(
                                    fontSize: 11.5,
                                    color: palette.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${genre.percentage.toStringAsFixed(0)}%',
                                style: GoogleFonts.oswald(
                                  fontSize: 10.5,
                                  color: palette.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _SeriesRow extends StatelessWidget {
  const _SeriesRow({required this.series});

  final List<Titre> series;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final titre in series)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _SeriesCard(titre: titre),
          ),
      ],
    );
  }
}

class _SeriesCard extends StatelessWidget {
  const _SeriesCard({required this.titre});

  final Titre titre;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: AppPalette.cardSurface(context),
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          if (titre.id != null) context.push('/titre/${titre.id}');
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: palette.outlineVariant),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: PosterImage(path: titre.imagePath, title: titre.nom),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      titre.nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.anton(
                        fontSize: 13,
                        color: palette.onSurface,
                      ),
                    ),
                    Text(
                      titre.progressLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.oswald(
                        fontSize: 10.5,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: palette.surfaceLowest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  titre.vu ? 'Terminée' : 'En cours',
                  style: GoogleFonts.oswald(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: palette.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({required this.titre});

  final Titre titre;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: AppPalette.cardSurface(context),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          if (titre.id != null) context.push('/titre/${titre.id}');
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: palette.outlineVariant),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  width: 42,
                  height: 60,
                  child: PosterImage(path: titre.imagePath, title: titre.nom),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titre.nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.oswald(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: palette.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Vu le ${formatShortDate(titre.dateVisionnage)}',
                      style: GoogleFonts.oswald(
                        fontSize: 11,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (titre.note != null)
                RatingPill(note: titre.note!, compact: true),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: palette.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeSummary extends StatelessWidget {
  const _TimeSummary({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final total = data.watchedMinutes + data.remainingMinutes;
    final progress = total == 0 ? 0.0 : data.watchedMinutes / total;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.movie_filter_outlined,
                size: 18,
                color: palette.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Progression de votre collection',
                  style: GoogleFonts.oswald(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: palette.onSurface,
                  ),
                ),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(0)} %',
                style: GoogleFonts.anton(
                  fontSize: 17,
                  color: palette.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: palette.surfaceHigh,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            '${formatTotalDuration(data.watchedMinutes)} vus · '
            '${formatTotalDuration(data.remainingMinutes)} à voir',
            style: GoogleFonts.oswald(
              fontSize: 11,
              color: palette.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardLoading extends StatelessWidget {
  const _DashboardLoading();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
