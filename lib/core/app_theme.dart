import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_palette.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(AppPalette.light, Brightness.light);
  static ThemeData dark() => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final textTheme = TextTheme(
      displayLarge: GoogleFonts.anton(
        fontSize: 48,
        height: 1.05,
        color: p.onSurface,
        letterSpacing: 0.2,
      ),
      displayMedium: GoogleFonts.anton(
        fontSize: 38,
        height: 1.08,
        color: p.onSurface,
      ),
      displaySmall: GoogleFonts.anton(
        fontSize: 30,
        height: 1.1,
        color: p.onSurface,
      ),
      headlineLarge: GoogleFonts.anton(
        fontSize: 26,
        height: 1.15,
        color: p.onSurface,
      ),
      headlineMedium: GoogleFonts.anton(
        fontSize: 22,
        height: 1.2,
        color: p.onSurface,
      ),
      headlineSmall: GoogleFonts.anton(
        fontSize: 19,
        height: 1.2,
        color: p.onSurface,
      ),
      titleLarge: GoogleFonts.oswald(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: p.onSurface,
      ),
      titleMedium: GoogleFonts.oswald(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: p.onSurface,
      ),
      titleSmall: GoogleFonts.oswald(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: p.onSurface,
      ),
      bodyLarge: GoogleFonts.oswald(
        fontSize: 16,
        height: 1.5,
        color: p.onSurface,
      ),
      bodyMedium: GoogleFonts.oswald(
        fontSize: 14,
        height: 1.45,
        color: p.onSurface,
      ),
      bodySmall: GoogleFonts.oswald(
        fontSize: 12,
        height: 1.4,
        color: p.onSurfaceVariant,
      ),
      labelLarge: GoogleFonts.oswald(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: p.onSurface,
      ),
      labelMedium: GoogleFonts.oswald(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: p.onSurface,
      ),
      labelSmall: GoogleFonts.oswald(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: p.onSurfaceVariant,
      ),
    );

    const radius = BorderRadius.all(Radius.circular(8));

    OutlineInputBorder inputBorder(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.primaryContainer,
      onPrimaryContainer: p.onPrimaryContainer,
      secondary: p.secondary,
      onSecondary: p.onSecondary,
      secondaryContainer: p.secondaryContainer,
      onSecondaryContainer: p.onSecondaryContainer,
      tertiary: BrandColors.pink,
      onTertiary: Colors.white,
      error: p.error,
      onError: p.onError,
      errorContainer: p.errorContainer,
      onErrorContainer: p.onErrorContainer,
      surface: p.surface,
      onSurface: p.onSurface,
      surfaceContainerHighest: p.surfaceHigh,
      onSurfaceVariant: p.onSurfaceVariant,
      outline: p.outline,
      outlineVariant: p.outlineVariant,
      shadow: p.shadow,
      scrim: Colors.black54,
      inverseSurface: isDark ? p.paperInverse : p.inkInverse,
      onInverseSurface: isDark ? p.inkInverse : p.paperInverse,
      inversePrimary: BrandColors.purple,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      fontFamily: 'Oswald',
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[p],
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: p.onSurface, size: 22),
        titleTextStyle: GoogleFonts.anton(
          fontSize: 18,
          color: p.onSurface,
          letterSpacing: 0.3,
        ),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: AppPalette.cardSurfaceFrom(p, brightness),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: p.outlineVariant),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppPalette.cardSurfaceFrom(p, brightness),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: GoogleFonts.anton(fontSize: 22, color: p.onSurface),
        contentTextStyle: GoogleFonts.oswald(
          fontSize: 15,
          height: 1.45,
          color: p.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppPalette.cardSurfaceFrom(p, brightness),
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: AppPalette.cardSurfaceFrom(p, brightness),
        modalBarrierColor: Colors.black.withValues(alpha: 0.55),
        showDragHandle: true,
        dragHandleColor: p.outlineVariant,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: p.surfaceLowest,
        hintStyle: GoogleFonts.oswald(fontSize: 15, color: p.outline),
        labelStyle: GoogleFonts.oswald(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: p.onSurfaceVariant,
        ),
        floatingLabelStyle: GoogleFonts.oswald(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: p.secondary,
        ),
        prefixIconColor: p.onSurfaceVariant,
        suffixIconColor: p.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: inputBorder(p.outlineVariant),
        enabledBorder: inputBorder(p.outlineVariant),
        focusedBorder: inputBorder(p.secondary, width: 2),
        errorBorder: inputBorder(p.error),
        focusedErrorBorder: inputBorder(p.error, width: 2),
        errorStyle: GoogleFonts.oswald(fontSize: 12, color: p.error),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.primaryContainer,
          foregroundColor: Colors.white,
          disabledBackgroundColor: p.surfaceHigh,
          disabledForegroundColor: p.onSurfaceVariant,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: GoogleFonts.oswald(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primaryContainer,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: GoogleFonts.oswald(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: p.onSurface,
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: p.outlineVariant),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: GoogleFonts.oswald(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.primary,
          textStyle: GoogleFonts.oswald(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: p.onSurface,
          highlightColor: p.primary.withValues(alpha: 0.12),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.primaryContainer,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return isDark ? p.outline : Colors.white;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.primaryContainer;
          return p.surfaceHigh;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.transparent;
          return p.outlineVariant;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.primaryContainer;
          return Colors.transparent;
        }),
        checkColor: const WidgetStatePropertyAll(Colors.white),
        side: BorderSide(color: p.outlineVariant, width: 1.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surfaceLow,
        selectedColor: p.secondaryContainer,
        disabledColor: p.surfaceLow,
        labelStyle: GoogleFonts.oswald(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: p.onSurface,
        ),
        secondaryLabelStyle: GoogleFonts.oswald(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: p.onSurface,
        ),
        side: BorderSide(color: p.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        showCheckmark: false,
      ),
      dividerTheme: DividerThemeData(
        color: p.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.surfaceHigh,
        contentTextStyle: GoogleFonts.oswald(fontSize: 14, color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        insetPadding: const EdgeInsets.all(16),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.primaryContainer,
        linearTrackColor: p.surfaceHigh,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: p.surfaceLowest,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: p.primaryContainer,
        headerForegroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surfaceLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.oswald(fontSize: 14, color: p.onSurface),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: p.surfaceHigh,
          borderRadius: BorderRadius.circular(6),
        ),
        textStyle: GoogleFonts.oswald(fontSize: 12, color: p.onSurface),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.secondary,
        selectionColor: p.secondary.withValues(alpha: 0.25),
        selectionHandleColor: p.secondary,
      ),
    );
  }
}

extension on AppPalette {
  Color get paperInverse => const Color(0xFFF8FAFC);
  Color get inkInverse => const Color(0xFF100F1C);
}
