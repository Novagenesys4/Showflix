import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';
import '../data/models/titre.dart';
import 'poster_image.dart';

class TitreCard extends StatelessWidget {
  const TitreCard({
    super.key,
    required this.titre,
    required this.onTap,
    this.onLongPress,
    this.hero = false,
  });

  final Titre titre;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final tag = 'titre-poster-${titre.id ?? titre.nom}';

    Widget poster = PosterImage(path: titre.imagePath, title: titre.nom);
    if (hero) {
      poster = Hero(tag: tag, child: poster);
    }

    return Semantics(
      button: true,
      label: '${titre.nom}, ${titre.typeLabel}, ${titre.annee}',
      child: Material(
        color: AppPalette.cardSurface(context),
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: palette.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      poster,
                      Positioned(
                        left: 8,
                        top: 8,
                        child: _TypeBadge(
                          label: titre.badgeLabel,
                          palette: palette,
                        ),
                      ),
                      if (titre.vu && titre.note != null)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: _PosterRatingBadge(
                            note: titre.note!,
                            palette: palette,
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titre.nom,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.anton(
                            fontSize: 16,
                            height: 20 / 16,
                            color: palette.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          titre.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.oswald(
                            fontSize: 14,
                            height: 20 / 14,
                            fontWeight: FontWeight.w400,
                            color: palette.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.label, required this.palette});

  final String label;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: palette.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: GoogleFonts.oswald(
          fontSize: 12,
          height: 16 / 12,
          fontWeight: FontWeight.w600,
          color: palette.onSurface,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _PosterRatingBadge extends StatelessWidget {
  const _PosterRatingBadge({required this.note, required this.palette});

  final double note;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final label = note == note.roundToDouble()
        ? note.toStringAsFixed(0)
        : note.toStringAsFixed(1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: palette.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 14, color: palette.star),
          const SizedBox(width: 4),
          Text(
            '$label/5',
            style: GoogleFonts.oswald(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w600,
              color: palette.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
