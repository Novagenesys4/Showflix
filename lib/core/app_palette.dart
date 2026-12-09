import 'package:flutter/material.dart';

/// Palette sémantique ShowFlix, déclinée pour les thèmes clair et sombre.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceLowest,
    required this.surfaceLow,
    required this.surfaceContainer,
    required this.surfaceHigh,
    required this.surfaceHighest,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.star,
    required this.success,
    required this.successContainer,
    required this.shadow,
  });

  final Color background;
  final Color surface;
  final Color surfaceLowest;
  final Color surfaceLow;
  final Color surfaceContainer;
  final Color surfaceHigh;
  final Color surfaceHighest;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color star;
  final Color success;
  final Color successContainer;
  final Color shadow;

  static const light = AppPalette(
    background: Color(0xFFF8FAFC),
    surface: Color(0xFFF8FAFC),
    surfaceLowest: Color(0xFFFFFFFF),
    surfaceLow: Color(0xFFF1F5F9),
    surfaceContainer: Color(0xFFE2E8F0),
    surfaceHigh: Color(0xFFCBD5E1),
    surfaceHighest: Color(0xFF94A3B8),
    onSurface: Color(0xFF100F1C),
    onSurfaceVariant: Color(0xFF475569),
    outline: Color(0xFF64748B),
    outlineVariant: Color(0xFFCBD5E1),
    primary: Color(0xFF6D28D9),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF8B5CF6),
    onPrimaryContainer: Color(0xFF0F0E1B),
    secondary: Color(0xFF241638),
    onSecondary: Color(0xFFF8FAFC),
    secondaryContainer: Color(0xFFF3E8FF),
    onSecondaryContainer: Color(0xFF241638),
    error: Color(0xFFC13515),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFF0ED),
    onErrorContainer: Color(0xFFC13515),
    star: Color(0xFFEC4899),
    success: Color(0xFF059669),
    successContainer: Color(0xFFD1FAE5),
    shadow: Color(0x140F172A),
  );

  static const dark = AppPalette(
    background: Color(0xFF100F1C),
    surface: Color(0xFF100F1C),
    surfaceLowest: Color(0xFF181326),
    surfaceLow: Color(0xFF241638),
    surfaceContainer: Color(0xFF2D1E45),
    surfaceHigh: Color(0xFF372654),
    surfaceHighest: Color(0xFF432F66),
    onSurface: Color(0xFFF8FAFC),
    onSurfaceVariant: Color(0xFFCBD5E1),
    outline: Color(0xFF94A3B8),
    outlineVariant: Color(0xFF3D2B59),
    primary: Color(0xFF8B5CF6),
    onPrimary: Color(0xFF0F0E1B),
    primaryContainer: Color(0xFF7C3AED),
    onPrimaryContainer: Color(0xFFF8FAFC),
    secondary: Color(0xFFEC4899),
    onSecondary: Color(0xFF100F1C),
    secondaryContainer: Color(0xFF3B1D4A),
    onSecondaryContainer: Color(0xFFF8FAFC),
    error: Color(0xFFFB7185),
    onError: Color(0xFF100F1C),
    errorContainer: Color(0xFF4C0519),
    onErrorContainer: Color(0xFFFFE4E6),
    star: Color(0xFFEC4899),
    success: Color(0xFF34D399),
    successContainer: Color(0xFF064E3B),
    shadow: Color(0x66000000),
  );

  static AppPalette of(BuildContext context) {
    return Theme.of(context).extension<AppPalette>() ?? AppPalette.dark;
  }

  /// Card surfaces in the prototype use the lowest surface in light mode and
  /// the low surface in dark mode.
  static Color cardSurface(BuildContext context) {
    final palette = of(context);
    return cardSurfaceFrom(palette, Theme.of(context).brightness);
  }

  static Color cardSurfaceFrom(AppPalette palette, Brightness brightness) {
    return brightness == Brightness.dark
        ? palette.surfaceLow
        : palette.surfaceLowest;
  }

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceLowest,
    Color? surfaceLow,
    Color? surfaceContainer,
    Color? surfaceHigh,
    Color? surfaceHighest,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? outline,
    Color? outlineVariant,
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? onSecondary,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? error,
    Color? onError,
    Color? errorContainer,
    Color? onErrorContainer,
    Color? star,
    Color? success,
    Color? successContainer,
    Color? shadow,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceLowest: surfaceLowest ?? this.surfaceLowest,
      surfaceLow: surfaceLow ?? this.surfaceLow,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      surfaceHighest: surfaceHighest ?? this.surfaceHighest,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      outline: outline ?? this.outline,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      secondaryContainer: secondaryContainer ?? this.secondaryContainer,
      onSecondaryContainer: onSecondaryContainer ?? this.onSecondaryContainer,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      errorContainer: errorContainer ?? this.errorContainer,
      onErrorContainer: onErrorContainer ?? this.onErrorContainer,
      star: star ?? this.star,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceLowest: mix(surfaceLowest, other.surfaceLowest),
      surfaceLow: mix(surfaceLow, other.surfaceLow),
      surfaceContainer: mix(surfaceContainer, other.surfaceContainer),
      surfaceHigh: mix(surfaceHigh, other.surfaceHigh),
      surfaceHighest: mix(surfaceHighest, other.surfaceHighest),
      onSurface: mix(onSurface, other.onSurface),
      onSurfaceVariant: mix(onSurfaceVariant, other.onSurfaceVariant),
      outline: mix(outline, other.outline),
      outlineVariant: mix(outlineVariant, other.outlineVariant),
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      primaryContainer: mix(primaryContainer, other.primaryContainer),
      onPrimaryContainer: mix(onPrimaryContainer, other.onPrimaryContainer),
      secondary: mix(secondary, other.secondary),
      onSecondary: mix(onSecondary, other.onSecondary),
      secondaryContainer: mix(secondaryContainer, other.secondaryContainer),
      onSecondaryContainer: mix(
        onSecondaryContainer,
        other.onSecondaryContainer,
      ),
      error: mix(error, other.error),
      onError: mix(onError, other.onError),
      errorContainer: mix(errorContainer, other.errorContainer),
      onErrorContainer: mix(onErrorContainer, other.onErrorContainer),
      star: mix(star, other.star),
      success: mix(success, other.success),
      successContainer: mix(successContainer, other.successContainer),
      shadow: mix(shadow, other.shadow),
    );
  }
}

/// Couleurs d'accent fixes de la marque.
abstract final class BrandColors {
  static const purple = Color(0xFF8B5CF6);
  static const deepPurple = Color(0xFF7C3AED);
  static const pink = Color(0xFFEC4899);
  static const ink = Color(0xFF100F1C);
  static const deepInk = Color(0xFF241638);
  static const paper = Color(0xFFF8FAFC);

  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [purple, pink],
  );

  static const genreColors = <Color>[
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFF38BDF8),
    Color(0xFFF59E0B),
    Color(0xFF10B981),
    Color(0xFFF43F5E),
    Color(0xFFA78BFA),
    Color(0xFF64748B),
  ];
}
