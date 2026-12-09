import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';

class AvatarView extends StatelessWidget {
  const AvatarView({
    super.key,
    this.avatar,
    required this.fallbackText,
    this.size = 56,
    this.radius = 16,
    this.fit = BoxFit.cover,
  });

  final String? avatar;
  final String fallbackText;
  final double size;
  final double radius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: _buildImage(context),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final source = avatar;
    if (source != null && source.isNotEmpty) {
      if (source.startsWith('assets/')) {
        return Image.asset(
          source,
          fit: fit,
          width: size,
          height: size,
          errorBuilder: (_, __, ___) => _fallback(context),
        );
      }
      if (source.startsWith('http')) {
        return CachedNetworkImage(
          imageUrl: source,
          fit: fit,
          width: size,
          height: size,
          placeholder: (_, __) => _fallback(context),
          errorWidget: (_, __, ___) => _fallback(context),
        );
      }
      return Image.file(
        File(source),
        fit: fit,
        width: size,
        height: size,
        errorBuilder: (_, __, ___) => _fallback(context),
      );
    }
    return _fallback(context);
  }

  Widget _fallback(BuildContext context) {
    final index = fallbackText.isEmpty
        ? 0
        : fallbackText.codeUnitAt(0) % BrandColors.genreColors.length;
    final color = BrandColors.genreColors[index];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color,
            Color.lerp(color, BrandColors.pink, 0.55)!,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        fallbackText.isEmpty ? '?' : fallbackText.substring(0, 1).toUpperCase(),
        style: GoogleFonts.anton(
          fontSize: size * 0.42,
          color: Colors.white,
          height: 1,
        ),
      ),
    );
  }
}

class SelectedAvatarRing extends StatelessWidget {
  const SelectedAvatarRing({
    super.key,
    required this.child,
    this.size = 56,
    this.radius = 16,
    this.selected = true,
    this.padding = 2.5,
  });

  final Widget child;
  final double size;
  final double radius;
  final bool selected;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius + padding),
        gradient: selected ? BrandColors.gradient : null,
        color: selected ? null : palette.outlineVariant,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: child,
      ),
    );
  }
}
