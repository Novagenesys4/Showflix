import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';

class PosterImage extends StatelessWidget {
  const PosterImage({
    super.key,
    this.path,
    required this.title,
    this.fit = BoxFit.cover,
    this.showTitleFallback = false,
  });

  final String? path;
  final String title;
  final BoxFit fit;
  final bool showTitleFallback;

  @override
  Widget build(BuildContext context) {
    final source = path;
    if (source != null && source.isNotEmpty) {
      if (source.startsWith('assets/')) {
        return Image.asset(
          source,
          fit: fit,
          errorBuilder: (_, __, ___) => _fallback(context),
        );
      }
      if (source.startsWith('http')) {
        return CachedNetworkImage(
          imageUrl: source,
          fit: fit,
          placeholder: (_, __) => _fallback(context),
          errorWidget: (_, __, ___) => _fallback(context),
        );
      }
      return Image.file(
        File(source),
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(context),
      );
    }
    return _fallback(context);
  }

  Widget _fallback(BuildContext context) {
    final index = title.isEmpty
        ? 0
        : title.codeUnitAt(0) % BrandColors.genreColors.length;
    final base = BrandColors.genreColors[index];
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(base, BrandColors.ink, 0.32)!,
            Color.lerp(base, BrandColors.pink, 0.45)!,
            BrandColors.ink,
          ],
          stops: const [0, 0.6, 1],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -24,
            top: -20,
            child: Icon(
              Icons.movie_filter_outlined,
              size: 120,
              color: Colors.white.withValues(alpha: 0.09),
            ),
          ),
          Positioned(
            left: -18,
            bottom: -30,
            child: Icon(
              Icons.local_movies_outlined,
              size: 110,
              color: Colors.white.withValues(alpha: 0.07),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.movie_creation_outlined,
                  size: 34,
                  color: Colors.white.withValues(alpha: 0.72),
                ),
                if (showTitleFallback) ...[
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.anton(
                        fontSize: 16,
                        height: 1.1,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
