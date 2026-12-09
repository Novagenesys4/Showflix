import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/formatters.dart';
import '../../data/models/titre.dart';
import '../../providers/titres_provider.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/info_row.dart';
import '../../widgets/poster_image.dart';
import '../../widgets/section_header.dart';
import '../../widgets/shared_list_dialogs.dart';

class TitreDetailScreen extends ConsumerWidget {
  const TitreDetailScreen({super.key, required this.titreId});

  final int titreId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titlesAsync = ref.watch(titresProvider);

    return titlesAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) => Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Fiche indisponible',
          message: 'Impossible de charger ce titre pour le moment.',
          actionLabel: 'Réessayer',
          actionIcon: Icons.refresh_rounded,
          onAction: () => ref.invalidate(titresProvider),
        ),
      ),
      data: (titles) {
        Titre? titre;
        for (final item in titles) {
          if (item.id == titreId) {
            titre = item;
            break;
          }
        }
        if (titre == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              icon: Icons.movie_filter_outlined,
              title: 'Titre introuvable',
              message: 'Ce titre a peut-être été supprimé de votre collection.',
            ),
          );
        }
        return _DetailBody(titre: titre);
      },
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.titre});

  final Titre titre;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final heroTag = 'titre-poster-${titre.id ?? titre.nom}';

    return Scaffold(
      backgroundColor: palette.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                    child: Row(
                      children: [
                        SurfaceIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Retour à la liste',
                          onPressed: () => context.pop(),
                        ),
                        Expanded(
                          child: Text(
                            'Fiche titre',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.oswald(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: palette.onSurface,
                            ),
                          ),
                        ),
                        SurfaceIconButton(
                          icon: Icons.edit_outlined,
                          tooltip: 'Modifier',
                          onPressed: () {
                            if (titre.id != null) {
                              context.push('/titre/${titre.id}/modifier');
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: heroTag,
                        child: PosterImage(
                          path: titre.imagePath,
                          title: titre.nom,
                          showTitleFallback: true,
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              palette.background.withValues(alpha: 0.55),
                              Colors.transparent,
                              Colors.transparent,
                              palette.background.withValues(alpha: 0.55),
                            ],
                            stops: const [0, 0.22, 0.72, 1],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Badge(
                        label: titre.typeLabel,
                        color: palette.onSurface,
                        background: palette.surfaceLow,
                      ),
                      _Badge(
                        label: titre.vu ? 'Déjà vu' : 'À voir',
                        color: palette.onSurface,
                        background: palette.surfaceLow,
                      ),
                      if (titre.isSerie && titre.saison != null)
                        _Badge(
                          label: titre.progressLabel,
                          color: palette.primary,
                          background: palette.surfaceLow,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    titre.nom,
                    style: GoogleFonts.anton(
                      fontSize: 22,
                      height: 1.03,
                      letterSpacing: 0.2,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    titre.subtitle,
                    style: GoogleFonts.oswald(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  if (titre.vu) ...[
                    const SizedBox(height: 16),
                    _RatingSection(titre: titre),
                  ],
                  SectionHeader(
                    title: 'Synopsis',
                    padding: const EdgeInsets.only(top: 16, bottom: 8),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titre.synopsis.trim().isEmpty
                            ? 'Aucun synopsis renseigné pour ce titre.'
                            : titre.synopsis,
                        style: GoogleFonts.oswald(
                          fontSize: 14,
                          height: 1.5,
                          color: titre.synopsis.trim().isEmpty
                              ? palette.outline
                              : palette.onSurfaceVariant,
                        ),
                      ),
                      if (titre.realisateur.trim().isNotEmpty ||
                          titre.acteurs.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          [
                            if (titre.realisateur.trim().isNotEmpty)
                              'De ${titre.realisateur.trim()}',
                            if (titre.acteurs.trim().isNotEmpty)
                              titre.acteurs.trim(),
                          ].join(' · '),
                          style: GoogleFonts.oswald(
                            fontSize: 12,
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Column(
                    children: [
                      InfoRow(
                        icon: Icons.movie_outlined,
                        label: 'Format',
                        value: titre.typeLabel,
                      ),
                      InfoRow(
                        icon: Icons.category_outlined,
                        label: 'Genre',
                        value: titre.genres.isEmpty ? '—' : titre.genreLabel,
                      ),
                      InfoRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Année',
                        value: titre.annee == 0 ? '—' : '${titre.annee}',
                      ),
                      InfoRow(
                        icon: Icons.timer_outlined,
                        label: 'Durée',
                        value: titre.durationLabel,
                      ),
                      InfoRow(
                        icon: Icons.live_tv_outlined,
                        label: 'Plateforme',
                        value: titre.plateforme,
                        showDivider: !titre.isSerie && !titre.vu,
                      ),
                      if (titre.isSerie)
                        InfoRow(
                          icon: Icons.video_library_outlined,
                          label: 'Saison / Épisode',
                          value: titre.saison == null
                              ? '—'
                              : 'Saison ${titre.saison}'
                                    '${titre.episode == null ? '' : ' · Épisode ${titre.episode}'}',
                          showDivider: !titre.vu,
                        ),
                      if (titre.vu)
                        InfoRow(
                          icon: Icons.event_available_outlined,
                          label: 'Vu le',
                          value: formatFrenchDate(titre.dateVisionnage),
                          showDivider: false,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryActionButton(
                      label: titre.vu ? 'Marqué comme vu' : 'Marquer comme vu',
                      icon: Icons.check_circle_outline_rounded,
                      height: 44,
                      onPressed: () async {
                        final wasSeen = titre.vu;
                        await ref
                            .read(titresProvider.notifier)
                            .toggleSeen(titre);
                        if (!context.mounted) return;
                        AppSnackBar.show(
                          context,
                          wasSeen
                              ? '« ${titre.nom} » repassé en À voir.'
                              : '« ${titre.nom} » marqué comme vu.',
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: [
                      Expanded(
                        child: SecondaryActionButton(
                          label: 'Partager',
                          icon: Icons.playlist_add_rounded,
                          onPressed: () =>
                              showAddToSharedListSheet(context, ref, titre),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SecondaryActionButton(
                          label: 'Modifier',
                          icon: Icons.edit_outlined,
                          onPressed: () {
                            if (titre.id != null) {
                              context.push('/titre/${titre.id}/modifier');
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () => _delete(context, ref),
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: palette.error,
                      ),
                      label: Text(
                        'Supprimer de ma collection',
                        style: TextStyle(color: palette.error),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Ajouté le ${formatShortDate(titre.dateAjout)}',
                      style: GoogleFonts.oswald(
                        fontSize: 11,
                        color: palette.outline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Supprimer ce titre ?',
      message:
          '« ${titre.nom} » sera retiré de votre collection. Cette action est définitive.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final notifier = ref.read(titresProvider.notifier);
    context.pop();
    await notifier.delete(titre);
  }
}

class _RatingSection extends ConsumerWidget {
  const _RatingSection({required this.titre});

  final Titre titre;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final note = titre.note;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: palette.outlineVariant),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                note == null ? '0' : formatNote(note),
                style: GoogleFonts.anton(
                  fontSize: 56,
                  height: 0.9,
                  color: palette.star,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '/ 5',
                style: GoogleFonts.oswald(
                  fontSize: 14,
                  color: palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            note == null
                ? 'Pas encore noté'
                : note >= 4.5
                ? 'Coup de cœur personnel'
                : 'Votre appréciation personnelle',
            style: GoogleFonts.oswald(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: palette.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 1; index <= 5; index++) ...[
                if (index > 1) const SizedBox(width: 8),
                Material(
                  color: palette.surfaceLow,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () async {
                      await ref
                          .read(titresProvider.notifier)
                          .setNote(titre, index.toDouble());
                      if (!context.mounted) return;
                      AppSnackBar.show(
                        context,
                        'Note enregistrée : ${formatNote(index.toDouble())} / 5',
                      );
                    },
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        note != null && note >= index
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 20,
                        color: note != null && note >= index
                            ? palette.star
                            : palette.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: GoogleFonts.oswald(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
