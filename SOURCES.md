# ShowFlix - code source complet

Export de `pubspec.yaml`, de tous les fichiers Dart de `lib/` et des tests de `test/`.

## `pubspec.yaml`

```yaml
name: showflix
description: "ShowFlix — votre cinémathèque personnelle, 100 % locale."
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: ^3.14.0

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  # Navigation & état
  cupertino_icons: ^1.0.8
  go_router: ^18.1.5
  flutter_riverpod: ^3.5.0

  # Stockage local
  sqflite: ^2.4.6
  sqflite_common_ffi: ^2.4.7
  shared_preferences: ^2.5.6
  path: ^1.9.1
  path_provider: ^2.1.6
  crypto: ^3.0.8

  # Médias & réseau
  image_picker: ^1.2.4
  cached_network_image: ^4.1.1
  http: ^1.6.0

  # UI
  google_fonts: ^9.0.0
  fl_chart: ^1.3.2
  intl: ^0.20.3

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  flutter_launcher_icons: ^0.14.4

flutter:
  uses-material-design: true

  assets:
    - assets/brand/
    - assets/avatars/
    - assets/images/

flutter_launcher_icons:
  android: true
  ios: true
  image_path: assets/brand/app_icon.png
  remove_alpha_ios: true
  background_color_ios: "#100F1C"
  adaptive_icon_background: "#100F1C"
  adaptive_icon_foreground: assets/brand/app_icon.png
  web:
    generate: true
    image_path: assets/brand/app_icon.png
    background_color: "#100F1C"
    theme_color: "#100F1C"
  windows:
    generate: true
    image_path: assets/brand/app_icon.png
    icon_size: 256
```

## `lib/app.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_router.dart';
import 'core/app_theme.dart';
import 'providers/settings_provider.dart';

class ShowFlixApp extends ConsumerWidget {
  const ShowFlixApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'ShowFlix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      routerConfig: router,
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [
        Locale('fr', 'FR'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: mediaQuery.textScaler.clamp(
              minScaleFactor: 0.9,
              maxScaleFactor: 1.2,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
```

## `lib/core/api_config.dart`

```dart
abstract final class ApiConfig {
  /// Clé TMDB fournie au build :
  /// flutter run --dart-define=TMDB_API_KEY=votre_cle
  static const tmdbApiKey = String.fromEnvironment('TMDB_API_KEY');

  /// Jeton de lecture TMDB (alternative à la clé v3).
  static const tmdbReadToken = String.fromEnvironment('TMDB_READ_TOKEN');

  /// Clé saisie depuis les réglages de l'application.
  static const tmdbKeyPreference = 'tmdb_api_key';

  static const tmdbImageBase = 'https://image.tmdb.org/t/p/w500';
}
```

## `lib/core/app_palette.dart`

```dart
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
      onSecondaryContainer:
          mix(onSecondaryContainer, other.onSecondaryContainer),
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
```

## `lib/core/app_router.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/auth/avatar_picker_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/lists/shared_list_detail_screen.dart';
import '../screens/lists/shared_lists_screen.dart';
import '../screens/profile/account_stats_screen.dart';
import '../screens/profile/friend_profile_screen.dart';
import '../screens/profile/profile_edit_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/shell/main_shell.dart';
import '../screens/titles/titre_detail_screen.dart';
import '../screens/titles/titre_form_screen.dart';
import '../screens/titles/titles_list_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefreshNotifier(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: refresh,
    redirect: (context, state) {
      final user = ref.read(authProvider);
      final location = state.matchedLocation;
      final isAuthRoute = location == '/login' || location == '/register';

      if (user == null && !isAuthRoute) return '/login';
      if (user != null && isAuthRoute) return '/accueil';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/avatar',
        builder: (context, state) => AvatarPickerScreen(
          source: state.uri.queryParameters['source'] ?? 'settings',
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/accueil',
            builder: (context, state) => const TitlesListScreen(),
          ),
          GoRoute(
            path: '/stats',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/reglages',
            builder: (context, state) => const SettingsScreen(),
          ),
          GoRoute(
            path: '/profil',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/titre/ajouter',
        builder: (context, state) => const TitreFormScreen(),
      ),
      GoRoute(
        path: '/titre/:id/modifier',
        builder: (context, state) => TitreFormScreen(
          titreId: int.tryParse(state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/titre/:id',
        builder: (context, state) => TitreDetailScreen(
          titreId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/listes',
        builder: (context, state) => const SharedListsScreen(),
      ),
      GoRoute(
        path: '/liste/:id',
        builder: (context, state) => SharedListDetailScreen(
          listId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/ami/:id',
        builder: (context, state) => FriendProfileScreen(
          friendId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/profil/modifier',
        builder: (context, state) => const ProfileEditScreen(),
      ),
      GoRoute(
        path: '/profil/statistiques',
        builder: (context, state) => const AccountStatsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page introuvable')),
      body: Center(
        child: TextButton(
          onPressed: () => context.go('/accueil'),
          child: const Text('Retour à l’accueil'),
        ),
      ),
    ),
  );
});

class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen(authProvider, (previous, next) {
      if (previous?.id != next?.id) notifyListeners();
    });
  }
}
```

## `lib/core/app_theme.dart`

```dart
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
        color: p.surfaceLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: p.outlineVariant),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surfaceLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: GoogleFonts.anton(
          fontSize: 22,
          color: p.onSurface,
        ),
        contentTextStyle: GoogleFonts.oswald(
          fontSize: 15,
          height: 1.45,
          color: p.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surfaceLowest,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: p.surfaceLowest,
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
        hintStyle: GoogleFonts.oswald(
          fontSize: 15,
          color: p.outline,
        ),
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
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
        backgroundColor: isDark ? p.surfaceHigh : p.secondary,
        contentTextStyle: GoogleFonts.oswald(
          fontSize: 14,
          color: Colors.white,
        ),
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
```

## `lib/core/formatters.dart`

```dart
const _frenchMonths = <String>[
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

String formatDuration(int minutes) {
  if (minutes <= 0) return '—';
  if (minutes < 60) return '${minutes}m';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '${hours}h' : '${hours}h ${rest.toString().padLeft(2, '0')}m';
}

String formatTotalDuration(int minutes) {
  if (minutes <= 0) return '0h';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return '${rest}m';
  return '${hours}h ${rest.toString().padLeft(2, '0')}m';
}

String formatNote(num? note) {
  if (note == null) return '—';
  final value = note.toDouble();
  return value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
}

String formatFrenchDate(DateTime? date) {
  if (date == null) return '—';
  return '${date.day} ${_frenchMonths[date.month - 1]} ${date.year}';
}

String formatShortDate(DateTime? date) {
  if (date == null) return '—';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String formatDateInput(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String formatCount(int count, String singular, [String? plural]) {
  return '$count ${count > 1 ? (plural ?? '${singular}s') : singular}';
}
```

## `lib/core/text_utils.dart`

```dart
/// Normalise un texte pour une recherche insensible à la casse et aux accents.
String normalizeText(String input) {
  const replacements = <String, String>{
    'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a',
    'ç': 'c',
    'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
    'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
    'ñ': 'n',
    'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o',
    'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u',
    'ý': 'y', 'ÿ': 'y',
    'œ': 'oe', 'æ': 'ae',
  };

  final buffer = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(replacements[char] ?? char);
  }
  return buffer.toString().trim();
}

bool matchesQuery(String value, String query) {
  if (query.trim().isEmpty) return true;
  return normalizeText(value).contains(normalizeText(query));
}
```

## `lib/core/validators.dart`

```dart
abstract final class Validators {
  static String? pseudo(String? value) {
    final pseudo = value?.trim() ?? '';
    if (pseudo.isEmpty) return 'Choisissez un pseudonyme.';
    if (pseudo.length < 2) return 'Le pseudonyme doit contenir au moins 2 caractères.';
    if (pseudo.length > 24) return '24 caractères maximum.';
    return null;
  }

  static String? password(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Saisissez un mot de passe.';
    if (password.length < 6) return '6 caractères minimum.';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Confirmez le mot de passe.';
    if (value != password) return 'Les mots de passe ne correspondent pas.';
    return null;
  }

  static String? titreNom(String? value) {
    final nom = value?.trim() ?? '';
    if (nom.isEmpty) return 'Le nom du titre est obligatoire.';
    if (nom.length < 2) return 'Au moins 2 caractères.';
    if (nom.length > 120) return '120 caractères maximum.';
    return null;
  }

  static String? year(String? value) {
    final year = int.tryParse(value?.trim() ?? '');
    final maxYear = DateTime.now().year + 2;
    if (year == null) return 'Année invalide.';
    if (year < 1888 || year > maxYear) return 'Entre 1888 et $maxYear.';
    return null;
  }

  static String? duration(String? value) {
    final minutes = int.tryParse(value?.trim() ?? '');
    if (minutes == null || minutes <= 0) return 'Durée invalide.';
    if (minutes > 1440) return 'Durée trop longue.';
    return null;
  }

  static String? requiredShort(String? value, {String? message}) {
    if (value == null || value.trim().isEmpty) {
      return message ?? 'Champ obligatoire.';
    }
    return null;
  }
}
```

## `lib/data/database/app_database.dart`

```dart
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Base SQLite locale unique de ShowFlix.
///
/// Toutes les données (profils, titres, listes partagées, amitiés) vivent
/// dans ce fichier. Vider les données de l'application efface donc tout.
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  static const databaseName = 'showflix_v2.db';
  static const schemaVersion = 1;

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final factory = databaseFactory;
    final directory = await factory.getDatabasesPath();
    final path = p.join(directory, databaseName);

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE profiles (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              pseudo TEXT NOT NULL COLLATE NOCASE UNIQUE,
              password_hash TEXT NOT NULL,
              password_salt TEXT NOT NULL,
              remember_me INTEGER NOT NULL DEFAULT 0,
              avatar TEXT,
              bio TEXT NOT NULL DEFAULT '',
              is_public INTEGER NOT NULL DEFAULT 1,
              notifications_enabled INTEGER NOT NULL DEFAULT 1,
              autoplay_trailers INTEGER NOT NULL DEFAULT 0,
              dark_mode INTEGER NOT NULL DEFAULT 1,
              created_at TEXT NOT NULL
            )
          ''');

          await db.execute('''
            CREATE TABLE titres (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              user_id INTEGER NOT NULL,
              nom TEXT NOT NULL,
              type TEXT NOT NULL,
              genres TEXT NOT NULL,
              annee INTEGER NOT NULL,
              duree INTEGER NOT NULL,
              plateforme TEXT NOT NULL,
              realisateur TEXT NOT NULL DEFAULT '',
              acteurs TEXT NOT NULL DEFAULT '',
              synopsis TEXT NOT NULL DEFAULT '',
              saison INTEGER,
              episode INTEGER,
              vu INTEGER NOT NULL DEFAULT 0,
              note REAL,
              date_visionnage TEXT,
              image_path TEXT,
              tmdb_id INTEGER,
              date_ajout TEXT NOT NULL,
              FOREIGN KEY (user_id) REFERENCES profiles (id) ON DELETE CASCADE
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_titres_user ON titres (user_id)',
          );

          await db.execute('''
            CREATE TABLE shared_lists (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              owner_id INTEGER NOT NULL,
              nom TEXT NOT NULL,
              description TEXT NOT NULL DEFAULT '',
              is_public INTEGER NOT NULL DEFAULT 1,
              created_at TEXT NOT NULL,
              FOREIGN KEY (owner_id) REFERENCES profiles (id) ON DELETE CASCADE
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_shared_lists_owner ON shared_lists (owner_id)',
          );

          await db.execute('''
            CREATE TABLE shared_list_items (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              list_id INTEGER NOT NULL,
              data TEXT NOT NULL,
              added_at TEXT NOT NULL,
              FOREIGN KEY (list_id) REFERENCES shared_lists (id) ON DELETE CASCADE
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_shared_items_list ON shared_list_items (list_id)',
          );

          await db.execute('''
            CREATE TABLE friendships (
              user_id INTEGER NOT NULL,
              friend_id INTEGER NOT NULL,
              created_at TEXT NOT NULL,
              PRIMARY KEY (user_id, friend_id),
              FOREIGN KEY (user_id) REFERENCES profiles (id) ON DELETE CASCADE,
              FOREIGN KEY (friend_id) REFERENCES profiles (id) ON DELETE CASCADE
            )
          ''');
        },
      ),
    );
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }
}
```

## `lib/data/models/app_settings.dart`

```dart
import 'package:flutter/material.dart';

/// Préférences globales de l'application.
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.dark,
    this.autoplayTrailers = false,
    this.notificationsEnabled = true,
    this.isPublic = true,
  });

  final ThemeMode themeMode;
  final bool autoplayTrailers;
  final bool notificationsEnabled;
  final bool isPublic;

  bool get isDark => themeMode == ThemeMode.dark;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? autoplayTrailers,
    bool? notificationsEnabled,
    bool? isPublic,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      autoplayTrailers: autoplayTrailers ?? this.autoplayTrailers,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      isPublic: isPublic ?? this.isPublic,
    );
  }
}
```

## `lib/data/models/shared_list.dart`

```dart
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'titre.dart';
import 'user_profile.dart';

@immutable
class SharedList {
  const SharedList({
    this.id,
    required this.ownerId,
    required this.nom,
    this.description = '',
    this.isPublic = true,
    required this.createdAt,
    this.ownerPseudo,
    this.ownerAvatar,
    this.itemCount = 0,
  });

  final int? id;
  final int ownerId;
  final String nom;
  final String description;
  final bool isPublic;
  final DateTime createdAt;
  final String? ownerPseudo;
  final String? ownerAvatar;
  final int itemCount;

  SharedList copyWith({
    int? id,
    int? ownerId,
    String? nom,
    String? description,
    bool? isPublic,
    DateTime? createdAt,
    String? ownerPseudo,
    String? ownerAvatar,
    int? itemCount,
  }) {
    return SharedList(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      nom: nom ?? this.nom,
      description: description ?? this.description,
      isPublic: isPublic ?? this.isPublic,
      createdAt: createdAt ?? this.createdAt,
      ownerPseudo: ownerPseudo ?? this.ownerPseudo,
      ownerAvatar: ownerAvatar ?? this.ownerAvatar,
      itemCount: itemCount ?? this.itemCount,
    );
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'owner_id': ownerId,
        'nom': nom,
        'description': description,
        'is_public': isPublic ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };

  factory SharedList.fromMap(Map<String, Object?> map) {
    return SharedList(
      id: map['id'] as int?,
      ownerId: map['owner_id'] as int? ?? 0,
      nom: map['nom'] as String? ?? '',
      description: map['description'] as String? ?? '',
      isPublic: (map['is_public'] as int? ?? 1) == 1,
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
              DateTime.now(),
      ownerPseudo: map['owner_pseudo'] as String?,
      ownerAvatar: map['owner_avatar'] as String?,
      itemCount: (map['item_count'] as num?)?.toInt() ?? 0,
    );
  }
}

@immutable
class SharedListItem {
  const SharedListItem({
    this.id,
    required this.listId,
    required this.titre,
    required this.addedAt,
  });

  final int? id;
  final int listId;
  final Titre titre;
  final DateTime addedAt;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'list_id': listId,
        'data': jsonEncode(titre.toJson()),
        'added_at': addedAt.toIso8601String(),
      };

  factory SharedListItem.fromMap(Map<String, Object?> map) {
    Titre titre;
    try {
      final decoded = jsonDecode(map['data'] as String? ?? '{}');
      titre = Titre.fromJson(
        decoded is Map<String, dynamic> ? decoded : <String, dynamic>{},
      );
    } catch (_) {
      titre = Titre(
        userId: 0,
        nom: 'Titre indisponible',
        type: TitreType.film,
        genres: const [],
        annee: 0,
        duree: 0,
        plateforme: 'Autre',
        dateAjout: DateTime.now(),
      );
    }
    return SharedListItem(
      id: map['id'] as int?,
      listId: map['list_id'] as int? ?? 0,
      titre: titre,
      addedAt:
          DateTime.tryParse(map['added_at'] as String? ?? '') ??
              DateTime.now(),
    );
  }
}

@immutable
class SharedListDetail {
  const SharedListDetail({
    required this.list,
    required this.owner,
    required this.items,
    required this.isOwner,
  });

  final SharedList list;
  final UserProfile owner;
  final List<SharedListItem> items;
  final bool isOwner;
}
```

## `lib/data/models/titre.dart`

```dart
import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/formatters.dart';

enum TitreType {
  film('Film', 'movie'),
  serie('Série', 'tv');

  const TitreType(this.label, this.tmdbValue);

  final String label;
  final String tmdbValue;

  static TitreType fromDb(String? value) {
    return value == 'serie' || value == 'Série' || value == 'tv'
        ? TitreType.serie
        : TitreType.film;
  }

  static TitreType fromTmdb(String? value) {
    return value == 'tv' ? TitreType.serie : TitreType.film;
  }
}

const kGenres = <String>[
  'Action',
  'Animation',
  'Aventure',
  'Comédie',
  'Crime',
  'Documentaire',
  'Drame',
  'Famille',
  'Fantastique',
  'Guerre',
  'Histoire',
  'Horreur',
  'Musique',
  'Mystère',
  'Romance',
  'Science-Fiction',
  'Thriller',
  'Western',
];

const kPlatforms = <String>[
  'Netflix',
  'Prime Video',
  'Disney+',
  'Canal+',
  'Apple TV+',
  'Max',
  'Paramount+',
  'Arte',
  'OCS',
  'MUBI',
  'Autre',
];

/// Un film ou une série de la cinémathèque personnelle.
@immutable
class Titre {
  const Titre({
    this.id,
    required this.userId,
    required this.nom,
    required this.type,
    required this.genres,
    required this.annee,
    required this.duree,
    required this.plateforme,
    this.realisateur = '',
    this.acteurs = '',
    this.synopsis = '',
    this.saison,
    this.episode,
    this.vu = false,
    this.note,
    this.dateVisionnage,
    this.imagePath,
    this.tmdbId,
    required this.dateAjout,
  });

  final int? id;
  final int userId;
  final String nom;
  final TitreType type;
  final List<String> genres;
  final int annee;
  final int duree;
  final String plateforme;
  final String realisateur;
  final String acteurs;
  final String synopsis;
  final int? saison;
  final int? episode;
  final bool vu;
  final double? note;
  final DateTime? dateVisionnage;
  final String? imagePath;
  final int? tmdbId;
  final DateTime dateAjout;

  bool get isSerie => type == TitreType.serie;

  String get typeLabel => type.label;

  String get genreLabel => genres.join(' · ');

  String get durationLabel => formatDuration(duree);

  String get ratingLabel => note == null ? '—' : formatNote(note);

  String get progressLabel {
    if (!isSerie) return typeLabel;
    if (saison == null) return typeLabel;
    final episodePart = episode == null ? '' : ' · Ép. $episode';
    return 'S$saison$episodePart';
  }

  String get badgeLabel => isSerie ? progressLabel : typeLabel;

  String get subtitle {
    final parts = <String>[
      if (genres.isNotEmpty) genreLabel,
      annee.toString(),
      durationLabel,
    ];
    return parts.join(' · ');
  }

  Titre copyWith({
    int? id,
    int? userId,
    String? nom,
    TitreType? type,
    List<String>? genres,
    int? annee,
    int? duree,
    String? plateforme,
    String? realisateur,
    String? acteurs,
    String? synopsis,
    Object? saison = _unset,
    Object? episode = _unset,
    bool? vu,
    Object? note = _unset,
    Object? dateVisionnage = _unset,
    Object? imagePath = _unset,
    Object? tmdbId = _unset,
    DateTime? dateAjout,
  }) {
    return Titre(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nom: nom ?? this.nom,
      type: type ?? this.type,
      genres: genres ?? this.genres,
      annee: annee ?? this.annee,
      duree: duree ?? this.duree,
      plateforme: plateforme ?? this.plateforme,
      realisateur: realisateur ?? this.realisateur,
      acteurs: acteurs ?? this.acteurs,
      synopsis: synopsis ?? this.synopsis,
      saison: saison == _unset ? this.saison : saison as int?,
      episode: episode == _unset ? this.episode : episode as int?,
      vu: vu ?? this.vu,
      note: note == _unset ? this.note : note as double?,
      dateVisionnage: dateVisionnage == _unset
          ? this.dateVisionnage
          : dateVisionnage as DateTime?,
      imagePath: imagePath == _unset ? this.imagePath : imagePath as String?,
      tmdbId: tmdbId == _unset ? this.tmdbId : tmdbId as int?,
      dateAjout: dateAjout ?? this.dateAjout,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'nom': nom,
      'type': type.name,
      'genres': jsonEncode(genres),
      'annee': annee,
      'duree': duree,
      'plateforme': plateforme,
      'realisateur': realisateur,
      'acteurs': acteurs,
      'synopsis': synopsis,
      'saison': saison,
      'episode': episode,
      'vu': vu ? 1 : 0,
      'note': note,
      'date_visionnage': dateVisionnage?.toIso8601String(),
      'image_path': imagePath,
      'tmdb_id': tmdbId,
      'date_ajout': dateAjout.toIso8601String(),
    };
  }

  factory Titre.fromMap(Map<String, Object?> map) {
    final rawGenres = map['genres'];
    List<String> parsedGenres = const [];
    if (rawGenres is String && rawGenres.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawGenres);
        if (decoded is List) {
          parsedGenres = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {
        parsedGenres = rawGenres
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
    } else if (rawGenres is List) {
      parsedGenres = rawGenres.map((e) => e.toString()).toList();
    }

    return Titre(
      id: map['id'] as int?,
      userId: map['user_id'] as int? ?? 0,
      nom: map['nom'] as String? ?? '',
      type: TitreType.fromDb(map['type'] as String?),
      genres: parsedGenres,
      annee: map['annee'] as int? ?? 0,
      duree: map['duree'] as int? ?? 0,
      plateforme: map['plateforme'] as String? ?? 'Autre',
      realisateur: map['realisateur'] as String? ?? '',
      acteurs: map['acteurs'] as String? ?? '',
      synopsis: map['synopsis'] as String? ?? '',
      saison: map['saison'] as int?,
      episode: map['episode'] as int?,
      vu: (map['vu'] as int? ?? 0) == 1,
      note: (map['note'] as num?)?.toDouble(),
      dateVisionnage: DateTime.tryParse(
        map['date_visionnage'] as String? ?? '',
      ),
      imagePath: map['image_path'] as String?,
      tmdbId: map['tmdb_id'] as int?,
      dateAjout:
          DateTime.tryParse(map['date_ajout'] as String? ?? '') ??
              DateTime.now(),
    );
  }

  /// Snapshot complet utilisé par les listes partagées.
  Map<String, Object?> toJson() => {
        'nom': nom,
        'type': type.name,
        'genres': genres,
        'annee': annee,
        'duree': duree,
        'plateforme': plateforme,
        'realisateur': realisateur,
        'acteurs': acteurs,
        'synopsis': synopsis,
        'saison': saison,
        'episode': episode,
        'vu': vu,
        'note': note,
        'date_visionnage': dateVisionnage?.toIso8601String(),
        'image_path': imagePath,
        'tmdb_id': tmdbId,
        'date_ajout': dateAjout.toIso8601String(),
      };

  factory Titre.fromJson(Map<String, Object?> json) {
    return Titre(
      userId: 0,
      nom: json['nom'] as String? ?? '',
      type: TitreType.fromDb(json['type'] as String?),
      genres: (json['genres'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      annee: (json['annee'] as num?)?.toInt() ?? 0,
      duree: (json['duree'] as num?)?.toInt() ?? 0,
      plateforme: json['plateforme'] as String? ?? 'Autre',
      realisateur: json['realisateur'] as String? ?? '',
      acteurs: json['acteurs'] as String? ?? '',
      synopsis: json['synopsis'] as String? ?? '',
      saison: (json['saison'] as num?)?.toInt(),
      episode: (json['episode'] as num?)?.toInt(),
      vu: json['vu'] == true,
      note: (json['note'] as num?)?.toDouble(),
      dateVisionnage:
          DateTime.tryParse(json['date_visionnage'] as String? ?? ''),
      imagePath: json['image_path'] as String?,
      tmdbId: (json['tmdb_id'] as num?)?.toInt(),
      dateAjout:
          DateTime.tryParse(json['date_ajout'] as String? ?? '') ??
              DateTime.now(),
    );
  }

  static const _unset = Object();
}
```

## `lib/data/models/user_profile.dart`

```dart
import 'package:flutter/material.dart';

/// Compte local ShowFlix. Aucune donnée ne quitte l'appareil.
@immutable
class UserProfile {
  const UserProfile({
    this.id,
    required this.pseudo,
    required this.passwordHash,
    required this.passwordSalt,
    this.rememberMe = false,
    this.avatar,
    this.bio = '',
    this.isPublic = true,
    this.notificationsEnabled = true,
    this.autoplayTrailers = false,
    this.darkMode = true,
    required this.createdAt,
  });

  final int? id;
  final String pseudo;
  final String passwordHash;
  final String passwordSalt;
  final bool rememberMe;

  /// Chemin d'un asset (`assets/avatars/...`) ou d'un fichier local.
  final String? avatar;
  final String bio;
  final bool isPublic;
  final bool notificationsEnabled;
  final bool autoplayTrailers;
  final bool darkMode;
  final DateTime createdAt;

  String get initials {
    final trimmed = pseudo.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed.substring(0, 1).toUpperCase();
  }

  String get memberSinceLabel => 'Membre depuis ${createdAt.year}';

  UserProfile copyWith({
    int? id,
    String? pseudo,
    String? passwordHash,
    String? passwordSalt,
    bool? rememberMe,
    Object? avatar = _unset,
    String? bio,
    bool? isPublic,
    bool? notificationsEnabled,
    bool? autoplayTrailers,
    bool? darkMode,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      pseudo: pseudo ?? this.pseudo,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      rememberMe: rememberMe ?? this.rememberMe,
      avatar: avatar == _unset ? this.avatar : avatar as String?,
      bio: bio ?? this.bio,
      isPublic: isPublic ?? this.isPublic,
      notificationsEnabled:
          notificationsEnabled ?? this.notificationsEnabled,
      autoplayTrailers: autoplayTrailers ?? this.autoplayTrailers,
      darkMode: darkMode ?? this.darkMode,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'pseudo': pseudo,
      'password_hash': passwordHash,
      'password_salt': passwordSalt,
      'remember_me': rememberMe ? 1 : 0,
      'avatar': avatar,
      'bio': bio,
      'is_public': isPublic ? 1 : 0,
      'notifications_enabled': notificationsEnabled ? 1 : 0,
      'autoplay_trailers': autoplayTrailers ? 1 : 0,
      'dark_mode': darkMode ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory UserProfile.fromMap(Map<String, Object?> map) {
    return UserProfile(
      id: map['id'] as int?,
      pseudo: map['pseudo'] as String? ?? '',
      passwordHash: map['password_hash'] as String? ?? '',
      passwordSalt: map['password_salt'] as String? ?? '',
      rememberMe: (map['remember_me'] as int? ?? 0) == 1,
      avatar: map['avatar'] as String?,
      bio: map['bio'] as String? ?? '',
      isPublic: (map['is_public'] as int? ?? 1) == 1,
      notificationsEnabled:
          (map['notifications_enabled'] as int? ?? 1) == 1,
      autoplayTrailers: (map['autoplay_trailers'] as int? ?? 0) == 1,
      darkMode: (map['dark_mode'] as int? ?? 1) == 1,
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
              DateTime.now(),
    );
  }

  static const _unset = Object();
}
```

## `lib/data/repositories/auth_repository.dart`

```dart
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/user_profile.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AuthRepository {
  AuthRepository(this._database);

  final AppDatabase _database;

  Future<List<UserProfile>> getProfiles() async {
    final db = await _database.database;
    final rows = await db.query('profiles', orderBy: 'created_at ASC');
    return rows.map(UserProfile.fromMap).toList();
  }

  Future<UserProfile?> getProfile(int id) async {
    final db = await _database.database;
    final rows = await db.query(
      'profiles',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  Future<bool> pseudoExists(String pseudo, {int? exceptId}) async {
    final db = await _database.database;
    final rows = await db.query(
      'profiles',
      columns: ['id'],
      where: exceptId == null
          ? 'pseudo = ? COLLATE NOCASE'
          : 'pseudo = ? COLLATE NOCASE AND id != ?',
      whereArgs: exceptId == null ? [pseudo.trim()] : [pseudo.trim(), exceptId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<UserProfile> register({
    required String pseudo,
    required String password,
    required bool rememberMe,
    bool darkMode = true,
  }) async {
    final cleanPseudo = pseudo.trim();
    if (await pseudoExists(cleanPseudo)) {
      throw const AuthException('Ce pseudonyme est déjà utilisé.');
    }

    final salt = _generateSalt();
    final profile = UserProfile(
      pseudo: cleanPseudo,
      passwordHash: _hashPassword(password, salt),
      passwordSalt: salt,
      rememberMe: rememberMe,
      isPublic: true,
      notificationsEnabled: true,
      autoplayTrailers: false,
      darkMode: darkMode,
      createdAt: DateTime.now(),
    );

    final db = await _database.database;
    try {
      final id = await db.insert('profiles', profile.toMap());
      return profile.copyWith(id: id);
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw const AuthException('Ce pseudonyme est déjà utilisé.');
      }
      throw const AuthException(
        'Impossible de créer le compte. Réessayez.',
      );
    }
  }

  Future<UserProfile> login({
    required UserProfile profile,
    required String password,
    required bool rememberMe,
  }) async {
    final fresh = profile.id == null ? null : await getProfile(profile.id!);
    if (fresh == null) {
      throw const AuthException('Ce profil n’existe plus.');
    }
    final hash = _hashPassword(password, fresh.passwordSalt);
    if (!_constantTimeEquals(hash, fresh.passwordHash)) {
      throw const AuthException('Mot de passe incorrect.');
    }

    final updated = fresh.copyWith(rememberMe: rememberMe);
    await updateProfile(updated);
    return updated;
  }

  Future<UserProfile> loginRemembered(UserProfile profile) async {
    if (profile.id == null) {
      throw const AuthException('Profil introuvable.');
    }
    final fresh = await getProfile(profile.id!);
    if (fresh == null) {
      throw const AuthException('Ce profil n’existe plus.');
    }
    if (!fresh.rememberMe) {
      throw const AuthException(
        'La connexion rapide est désactivée pour ce profil.',
      );
    }
    return fresh;
  }

  Future<void> updateProfile(UserProfile profile) async {
    if (profile.id == null) return;
    final db = await _database.database;
    await db.update(
      'profiles',
      profile.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }

  Future<void> changePseudo(UserProfile profile, String pseudo) async {
    if (profile.id == null) {
      throw const AuthException('Profil introuvable.');
    }
    if (await pseudoExists(pseudo, exceptId: profile.id)) {
      throw const AuthException('Ce pseudonyme est déjà utilisé.');
    }
    await updateProfile(profile.copyWith(pseudo: pseudo.trim()));
  }

  Future<bool> verifyPassword(UserProfile profile, String password) async {
    final hash = _hashPassword(password, profile.passwordSalt);
    return _constantTimeEquals(hash, profile.passwordHash);
  }

  Future<void> deleteProfile(int id) async {
    final db = await _database.database;
    await db.delete('profiles', where: 'id = ?', whereArgs: [id]);
  }

  String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(24, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPassword(String password, String salt) {
    return sha256.convert(utf8.encode('$salt::$password')).toString();
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }
}
```

## `lib/data/repositories/friend_repository.dart`

```dart
import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/user_profile.dart';

class FriendRepository {
  FriendRepository(this._database);

  final AppDatabase _database;

  Future<List<UserProfile>> getFriends(int userId) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''SELECT p.* FROM profiles p
         INNER JOIN friendships f ON f.friend_id = p.id
         WHERE f.user_id = ?
         ORDER BY p.pseudo COLLATE NOCASE ASC''',
      [userId],
    );
    return rows.map(UserProfile.fromMap).toList();
  }

  Future<List<UserProfile>> getSuggestions(int userId) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''SELECT * FROM profiles
         WHERE id != ?
           AND id NOT IN (SELECT friend_id FROM friendships WHERE user_id = ?)
         ORDER BY pseudo COLLATE NOCASE ASC''',
      [userId, userId],
    );
    return rows.map(UserProfile.fromMap).toList();
  }

  Future<UserProfile?> getProfile(int id) async {
    final db = await _database.database;
    final rows = await db.query(
      'profiles',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  Future<bool> areFriends(int userId, int friendId) async {
    final db = await _database.database;
    final rows = await db.query(
      'friendships',
      columns: ['user_id'],
      where: 'user_id = ? AND friend_id = ?',
      whereArgs: [userId, friendId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> addFriend(int userId, int friendId) async {
    if (userId == friendId) return;
    final db = await _database.database;
    final now = DateTime.now().toIso8601String();
    await db.transaction((txn) async {
      await txn.insert(
        'friendships',
        {
          'user_id': userId,
          'friend_id': friendId,
          'created_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      await txn.insert(
        'friendships',
        {
          'user_id': friendId,
          'friend_id': userId,
          'created_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    });
  }

  Future<void> removeFriend(int userId, int friendId) async {
    final db = await _database.database;
    await db.delete(
      'friendships',
      where: '(user_id = ? AND friend_id = ?) OR (user_id = ? AND friend_id = ?)',
      whereArgs: [userId, friendId, friendId, userId],
    );
  }

  Future<int> friendCount(int userId) async {
    final db = await _database.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM friendships WHERE user_id = ?',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> sharedTitlesCount(int userId) async {
    final db = await _database.database;
    final result = await db.rawQuery(
      '''SELECT COUNT(*) AS total
         FROM shared_list_items i
         INNER JOIN shared_lists l ON l.id = i.list_id
         WHERE l.owner_id = ? AND l.is_public = 1''',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> listCount(int userId) async {
    final db = await _database.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM shared_lists WHERE owner_id = ?',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
```

## `lib/data/repositories/shared_list_repository.dart`

```dart
import 'dart:convert';

import '../database/app_database.dart';
import '../models/shared_list.dart';
import '../models/titre.dart';
import '../models/user_profile.dart';
import 'titre_repository.dart';

class SharedListRepository {
  SharedListRepository(this._database, this._titres);

  final AppDatabase _database;
  final TitreRepository _titres;

  String get _selectBase => '''
    SELECT l.*, p.pseudo AS owner_pseudo, p.avatar AS owner_avatar,
      (SELECT COUNT(*) FROM shared_list_items i WHERE i.list_id = l.id) AS item_count
    FROM shared_lists l
    INNER JOIN profiles p ON p.id = l.owner_id
  ''';

  Future<List<SharedList>> getOwnLists(int ownerId) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '$_selectBase WHERE l.owner_id = ? ORDER BY l.created_at DESC',
      [ownerId],
    );
    return rows.map(SharedList.fromMap).toList();
  }

  Future<List<SharedList>> getSharedWithMe(int userId) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''$_selectBase
         WHERE l.is_public = 1
           AND l.owner_id != ?
           AND l.owner_id IN (
             SELECT friend_id FROM friendships WHERE user_id = ?
           )
         ORDER BY l.created_at DESC''',
      [userId, userId],
    );
    return rows.map(SharedList.fromMap).toList();
  }

  Future<List<SharedList>> getPublicListsByOwner(
    int ownerId, {
    bool includePrivate = false,
  }) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''$_selectBase
         WHERE l.owner_id = ? ${includePrivate ? '' : 'AND l.is_public = 1'}
         ORDER BY l.created_at DESC''',
      [ownerId],
    );
    return rows.map(SharedList.fromMap).toList();
  }

  Future<SharedList> create({
    required int ownerId,
    required String nom,
    String description = '',
    bool isPublic = true,
  }) async {
    final db = await _database.database;
    final list = SharedList(
      ownerId: ownerId,
      nom: nom.trim(),
      description: description.trim(),
      isPublic: isPublic,
      createdAt: DateTime.now(),
    );
    final id = await db.insert('shared_lists', list.toMap());
    return list.copyWith(id: id);
  }

  Future<void> update(SharedList list) async {
    if (list.id == null) return;
    final db = await _database.database;
    await db.update(
      'shared_lists',
      list.toMap()..remove('id'),
      where: 'id = ? AND owner_id = ?',
      whereArgs: [list.id, list.ownerId],
    );
  }

  Future<void> delete(int id, int ownerId) async {
    final db = await _database.database;
    await db.delete(
      'shared_lists',
      where: 'id = ? AND owner_id = ?',
      whereArgs: [id, ownerId],
    );
  }

  Future<SharedListDetail?> getDetail({
    required int listId,
    required int viewerId,
  }) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '$_selectBase WHERE l.id = ? LIMIT 1',
      [listId],
    );
    if (rows.isEmpty) return null;

    final list = SharedList.fromMap(rows.first);
    final ownerRows = await db.query(
      'profiles',
      where: 'id = ?',
      whereArgs: [list.ownerId],
      limit: 1,
    );
    if (ownerRows.isEmpty) return null;
    final owner = UserProfile.fromMap(ownerRows.first);

    final itemRows = await db.query(
      'shared_list_items',
      where: 'list_id = ?',
      whereArgs: [listId],
      orderBy: 'added_at DESC',
    );

    return SharedListDetail(
      list: list,
      owner: owner,
      items: itemRows.map(SharedListItem.fromMap).toList(),
      isOwner: list.ownerId == viewerId,
    );
  }

  Future<void> addTitre({
    required int listId,
    required Titre titre,
  }) async {
    final db = await _database.database;
    await db.insert('shared_list_items', {
      'list_id': listId,
      'data': jsonEncode(titre.toJson()),
      'added_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> removeItem(int itemId) async {
    final db = await _database.database;
    await db.delete(
      'shared_list_items',
      where: 'id = ?',
      whereArgs: [itemId],
    );
  }

  Future<int> importAll({
    required SharedListDetail detail,
    required int userId,
  }) async {
    var imported = 0;
    for (final item in detail.items) {
      final added = await importItem(item.titre, userId);
      if (added) imported++;
    }
    return imported;
  }

  Future<bool> importItem(Titre source, int userId) {
    return _titres.importTitre(source, userId);
  }
}
```

## `lib/data/repositories/titre_repository.dart`

```dart
import '../../core/text_utils.dart';
import '../database/app_database.dart';
import '../models/titre.dart';

class TitreRepository {
  TitreRepository(this._database);

  final AppDatabase _database;

  Future<List<Titre>> getAll(int userId) async {
    final db = await _database.database;
    final rows = await db.query(
      'titres',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date_ajout DESC',
    );
    return rows.map(Titre.fromMap).toList();
  }

  Future<Titre?> getById(int id, int userId) async {
    final db = await _database.database;
    final rows = await db.query(
      'titres',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Titre.fromMap(rows.first);
  }

  Future<Titre> insert(Titre titre) async {
    final db = await _database.database;
    final id = await db.insert('titres', titre.toMap());
    return titre.copyWith(id: id);
  }

  Future<void> update(Titre titre) async {
    if (titre.id == null) return;
    final db = await _database.database;
    await db.update(
      'titres',
      titre.toMap()..remove('id'),
      where: 'id = ? AND user_id = ?',
      whereArgs: [titre.id, titre.userId],
    );
  }

  Future<void> delete(int id, int userId) async {
    final db = await _database.database;
    await db.delete(
      'titres',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  Future<bool> hasDuplicate({
    required int userId,
    required String nom,
    required int annee,
    int? tmdbId,
  }) async {
    final db = await _database.database;
    if (tmdbId != null) {
      final rows = await db.query(
        'titres',
        columns: ['id'],
        where: 'user_id = ? AND tmdb_id = ?',
        whereArgs: [userId, tmdbId],
        limit: 1,
      );
      if (rows.isNotEmpty) return true;
    }

    final normalized = normalizeText(nom);
    final rows = await db.query(
      'titres',
      columns: ['nom'],
      where: 'user_id = ? AND annee = ?',
      whereArgs: [userId, annee],
    );
    return rows.any((row) => normalizeText(row['nom'] as String? ?? '') == normalized);
  }

  /// Importe un titre (liste partagée, liste d'un ami) dans la collection
  /// de l'utilisateur courant. Retourne `false` si le titre est déjà présent.
  Future<bool> importTitre(Titre source, int userId) async {
    final duplicate = await hasDuplicate(
      userId: userId,
      nom: source.nom,
      annee: source.annee,
      tmdbId: source.tmdbId,
    );
    if (duplicate) return false;

    final imported = Titre(
      userId: userId,
      nom: source.nom,
      type: source.type,
      genres: source.genres,
      annee: source.annee,
      duree: source.duree,
      plateforme: source.plateforme,
      realisateur: source.realisateur,
      acteurs: source.acteurs,
      synopsis: source.synopsis,
      saison: source.saison,
      episode: source.episode,
      vu: source.vu,
      note: source.note,
      dateVisionnage: source.dateVisionnage,
      imagePath: source.imagePath,
      tmdbId: source.tmdbId,
      dateAjout: DateTime.now(),
    );

    final db = await _database.database;
    await db.insert('titres', imported.toMap());
    return true;
  }

  Future<void> deleteAllForUser(int userId) async {
    final db = await _database.database;
    await db.delete('titres', where: 'user_id = ?', whereArgs: [userId]);
  }
}
```

## `lib/main.dart`

```dart
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app.dart';
import 'providers/app_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final preferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
      child: const ShowFlixApp(),
    ),
  );
}
```

## `lib/providers/app_providers.dart`

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database/app_database.dart';
import '../data/models/user_profile.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/friend_repository.dart';
import '../data/repositories/shared_list_repository.dart';
import '../data/repositories/titre_repository.dart';
import '../services/image_storage_service.dart';
import '../services/tmdb_service.dart';

/// Remplacé dans `main()` par l'instance réellement chargée.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden');
});

final databaseProvider = Provider<AppDatabase>((ref) => AppDatabase.instance);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(databaseProvider));
});

final titreRepositoryProvider = Provider<TitreRepository>((ref) {
  return TitreRepository(ref.watch(databaseProvider));
});

final sharedListRepositoryProvider = Provider<SharedListRepository>((ref) {
  return SharedListRepository(
    ref.watch(databaseProvider),
    ref.watch(titreRepositoryProvider),
  );
});

final friendRepositoryProvider = Provider<FriendRepository>((ref) {
  return FriendRepository(ref.watch(databaseProvider));
});

final imageStorageProvider = Provider<ImageStorageService>((ref) {
  return ImageStorageService();
});

final tmdbServiceProvider = Provider<TmdbService>((ref) {
  return TmdbService(ref.watch(sharedPreferencesProvider));
});

/// Tous les profils locaux affichés sur l'écran de connexion.
final profilesProvider = FutureProvider<List<UserProfile>>((ref) {
  return ref.watch(authRepositoryProvider).getProfiles();
});
```

## `lib/providers/auth_provider.dart`

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/user_profile.dart';
import '../data/repositories/auth_repository.dart';
import 'app_providers.dart';

final authProvider = NotifierProvider<AuthNotifier, UserProfile?>(
  AuthNotifier.new,
);

/// Profil actuellement connecté (null tant qu'aucune connexion n'a eu lieu).
class AuthNotifier extends Notifier<UserProfile?> {
  @override
  UserProfile? build() => null;

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<UserProfile> register({
    required String pseudo,
    required String password,
    required bool rememberMe,
    required bool darkMode,
  }) async {
    final profile = await _repository.register(
      pseudo: pseudo,
      password: password,
      rememberMe: rememberMe,
      darkMode: darkMode,
    );
    state = profile;
    ref.invalidate(profilesProvider);
    return profile;
  }

  Future<UserProfile> login({
    required UserProfile profile,
    required String password,
    required bool rememberMe,
  }) async {
    final authenticated = await _repository.login(
      profile: profile,
      password: password,
      rememberMe: rememberMe,
    );
    state = authenticated;
    ref.invalidate(profilesProvider);
    return authenticated;
  }

  Future<UserProfile> loginRemembered(UserProfile profile) async {
    final authenticated = await _repository.loginRemembered(profile);
    state = authenticated;
    return authenticated;
  }

  Future<void> updateProfile(UserProfile profile) async {
    await _repository.updateProfile(profile);
    if (state?.id == profile.id) {
      state = profile;
    }
    ref.invalidate(profilesProvider);
  }

  Future<void> updateCurrentProfile({
    Object? avatar = _unset,
    String? bio,
    String? pseudo,
    bool? rememberMe,
    bool? darkMode,
    bool? autoplayTrailers,
    bool? notificationsEnabled,
    bool? isPublic,
  }) async {
    final current = state;
    if (current == null) return;

    var updated = current.copyWith(
      avatar: avatar == _unset ? current.avatar : avatar as String?,
      bio: bio ?? current.bio,
      rememberMe: rememberMe ?? current.rememberMe,
      darkMode: darkMode ?? current.darkMode,
      autoplayTrailers: autoplayTrailers ?? current.autoplayTrailers,
      notificationsEnabled:
          notificationsEnabled ?? current.notificationsEnabled,
      isPublic: isPublic ?? current.isPublic,
    );

    if (pseudo != null && pseudo.trim() != current.pseudo) {
      await _repository.changePseudo(updated, pseudo.trim());
      updated = updated.copyWith(pseudo: pseudo.trim());
    }

    await _repository.updateProfile(updated);
    state = updated;
    ref.invalidate(profilesProvider);
  }

  Future<void> logout() async {
    state = null;
    ref.invalidate(profilesProvider);
  }

  Future<void> deleteAccount(String password) async {
    final current = state;
    if (current?.id == null) {
      throw const AuthException('Aucun compte connecté.');
    }
    final valid = await _repository.verifyPassword(current!, password);
    if (!valid) {
      throw const AuthException('Mot de passe incorrect.');
    }
    await _repository.deleteProfile(current.id!);
    state = null;
    ref.invalidate(profilesProvider);
  }
}

const _unset = Object();
```

## `lib/providers/dashboard_provider.dart`

```dart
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
    required this.seriesInProgress,
    required this.recentlySeen,
  });

  final int totalCount;
  final int seenCount;
  final int toSeeCount;
  final double? averageNote;
  final int watchedMinutes;
  final int remainingMinutes;
  final List<GenreStat> genres;
  final List<Titre> seriesInProgress;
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
      : rated.fold<double>(0, (sum, titre) => sum + titre.note!) /
          rated.length;

  final watchedMinutes = seen.fold<int>(0, (sum, titre) => sum + titre.duree);
  final remainingMinutes =
      toSee.fold<int>(0, (sum, titre) => sum + titre.duree);

  final genreCounts = <String, int>{};
  for (final titre in titles) {
    for (final genre in titre.genres) {
      genreCounts[genre] = (genreCounts[genre] ?? 0) + 1;
    }
  }
  final genreTotal = genreCounts.values.fold<int>(0, (sum, count) => sum + count);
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
        color: BrandColors.genreColors[
            index % BrandColors.genreColors.length],
      ),
  ];

  final series = titles
      .where((titre) => titre.isSerie && !titre.vu)
      .toList()
    ..sort((a, b) => b.dateAjout.compareTo(a.dateAjout));

  final recentlySeen = seen
      .where((titre) => titre.dateVisionnage != null)
      .toList()
    ..sort((a, b) => b.dateVisionnage!.compareTo(a.dateVisionnage!));

  return DashboardData(
    totalCount: titles.length,
    seenCount: seen.length,
    toSeeCount: toSee.length,
    averageNote: averageNote,
    watchedMinutes: watchedMinutes,
    remainingMinutes: remainingMinutes,
    genres: genreStats,
    seriesInProgress: series.take(4).toList(),
    recentlySeen: recentlySeen.take(4).toList(),
  );
}
```

## `lib/providers/settings_provider.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/app_settings.dart';
import '../data/models/user_profile.dart';
import 'app_providers.dart';
import 'auth_provider.dart';

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  static const _darkKey = 'settings_dark_mode';
  static const _autoplayKey = 'settings_autoplay';
  static const _notificationsKey = 'settings_notifications';
  static const _publicKey = 'settings_public';

  late SharedPreferences _preferences;

  @override
  AppSettings build() {
    _preferences = ref.watch(sharedPreferencesProvider);
    return AppSettings(
      themeMode: (_preferences.getBool(_darkKey) ?? true)
          ? ThemeMode.dark
          : ThemeMode.light,
      autoplayTrailers: _preferences.getBool(_autoplayKey) ?? false,
      notificationsEnabled: _preferences.getBool(_notificationsKey) ?? true,
      isPublic: _preferences.getBool(_publicKey) ?? true,
    );
  }

  /// Applique les préférences du profil qui vient de se connecter.
  Future<void> applyFromProfile(UserProfile profile) async {
    state = AppSettings(
      themeMode: profile.darkMode ? ThemeMode.dark : ThemeMode.light,
      autoplayTrailers: profile.autoplayTrailers,
      notificationsEnabled: profile.notificationsEnabled,
      isPublic: profile.isPublic,
    );
    await _saveToPreferences();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _saveToPreferences();
    await _syncProfile();
  }

  Future<void> setDarkMode(bool enabled) {
    return setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> setAutoplay(bool enabled) async {
    state = state.copyWith(autoplayTrailers: enabled);
    await _saveToPreferences();
    await _syncProfile();
  }

  Future<void> setNotifications(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await _saveToPreferences();
    await _syncProfile();
  }

  Future<void> setPublic(bool enabled) async {
    state = state.copyWith(isPublic: enabled);
    await _saveToPreferences();
    await _syncProfile();
  }

  Future<void> _saveToPreferences() async {
    await _preferences.setBool(_darkKey, state.isDark);
    await _preferences.setBool(_autoplayKey, state.autoplayTrailers);
    await _preferences.setBool(_notificationsKey, state.notificationsEnabled);
    await _preferences.setBool(_publicKey, state.isPublic);
  }

  Future<void> _syncProfile() async {
    final user = ref.read(authProvider);
    if (user == null) return;
    await ref.read(authProvider.notifier).updateCurrentProfile(
          darkMode: state.isDark,
          autoplayTrailers: state.autoplayTrailers,
          notificationsEnabled: state.notificationsEnabled,
          isPublic: state.isPublic,
        );
  }
}
```

## `lib/providers/social_providers.dart`

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/shared_list.dart';
import '../data/models/titre.dart';
import '../data/models/user_profile.dart';
import 'app_providers.dart';
import 'auth_provider.dart';

final mySharedListsProvider = FutureProvider<List<SharedList>>((ref) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return const [];
  return ref.read(sharedListRepositoryProvider).getOwnLists(user!.id!);
});

final sharedWithMeProvider = FutureProvider<List<SharedList>>((ref) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return const [];
  return ref.read(sharedListRepositoryProvider).getSharedWithMe(user!.id!);
});

final sharedListDetailProvider =
    FutureProvider.family<SharedListDetail?, int>((ref, listId) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return null;
  return ref.read(sharedListRepositoryProvider).getDetail(
        listId: listId,
        viewerId: user!.id!,
      );
});

final publicListsByOwnerProvider =
    FutureProvider.family<List<SharedList>, int>((ref, ownerId) {
  return ref
      .read(sharedListRepositoryProvider)
      .getPublicListsByOwner(ownerId);
});

final friendsProvider = FutureProvider<List<UserProfile>>((ref) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return const [];
  return ref.read(friendRepositoryProvider).getFriends(user!.id!);
});

final friendSuggestionsProvider = FutureProvider<List<UserProfile>>((ref) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return const [];
  return ref.read(friendRepositoryProvider).getSuggestions(user!.id!);
});

final friendsCountProvider = FutureProvider<int>((ref) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return 0;
  return ref.read(friendRepositoryProvider).friendCount(user!.id!);
});

final friendSharedTitlesCountProvider =
    FutureProvider.family<int, int>((ref, friendId) {
  return ref.read(friendRepositoryProvider).sharedTitlesCount(friendId);
});

@immutable
class FriendProfileData {
  const FriendProfileData({
    required this.profile,
    required this.titles,
    required this.sharedLists,
    required this.isFriend,
    required this.sharedTitlesCount,
  });

  final UserProfile profile;
  final List<Titre> titles;
  final List<SharedList> sharedLists;
  final bool isFriend;
  final int sharedTitlesCount;
}

final friendProfileProvider =
    FutureProvider.family<FriendProfileData?, int>((ref, friendId) async {
  final current = ref.watch(authProvider);
  if (current?.id == null) return null;

  final friendRepo = ref.read(friendRepositoryProvider);
  final profile = await friendRepo.getProfile(friendId);
  if (profile == null) return null;

  final isFriend = await friendRepo.areFriends(current!.id!, friendId);
  final titles = profile.isPublic
      ? await ref.read(titreRepositoryProvider).getAll(friendId)
      : const <Titre>[];
  final lists = await ref
      .read(sharedListRepositoryProvider)
      .getPublicListsByOwner(friendId);
  final sharedTitles =
      await friendRepo.sharedTitlesCount(friendId);

  return FriendProfileData(
    profile: profile,
    titles: titles,
    sharedLists: lists,
    isFriend: isFriend,
    sharedTitlesCount: sharedTitles,
  );
});
```

## `lib/providers/titres_provider.dart`

```dart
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
    final user = ref.watch(authProvider);
    if (user?.id == null) return const [];
    return ref.read(titreRepositoryProvider).getAll(user!.id!);
  }

  Future<Titre> add(Titre titre) async {
    final user = ref.read(authProvider);
    if (user?.id == null) {
      throw StateError('Aucun utilisateur connecté.');
    }
    final created = await ref.read(titreRepositoryProvider).insert(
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
    await _reload();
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
        ? titre.copyWith(
            vu: false,
            note: null,
            dateVisionnage: null,
          )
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
  added('Ordre d’ajout'),
  alpha('Alphabétique (A → Z)'),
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

class TitreQueryNotifier extends Notifier<TitreQuery> {
  @override
  TitreQuery build() => const TitreQuery();

  void setSeen(bool seen) {
    state = state.copyWith(seen: seen);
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
  return ref.watch(titresProvider).whenData(
        (all) => applyTitreQuery(all, query),
      );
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
    if (query.genres.isNotEmpty &&
        !titre.genres.any(query.genres.contains)) {
      return false;
    }
    if (query.search.trim().isNotEmpty) {
      final haystack = [
        titre.nom,
        titre.realisateur,
        titre.acteurs,
        titre.plateforme,
        ...titre.genres,
      ].join(' ');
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
```

## `lib/screens/auth/avatar_picker_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/showflix_logo.dart';

const _presetAvatars = <String>[
  'assets/avatars/avatar_1.png',
  'assets/avatars/avatar_2.png',
  'assets/avatars/avatar_3.png',
  'assets/avatars/avatar_4.png',
  'assets/avatars/avatar_5.png',
  'assets/avatars/avatar_6.png',
  'assets/avatars/cat.png',
];

class AvatarPickerScreen extends ConsumerStatefulWidget {
  const AvatarPickerScreen({super.key, this.source = 'signup'});

  final String source;

  @override
  ConsumerState<AvatarPickerScreen> createState() => _AvatarPickerScreenState();
}

class _AvatarPickerScreenState extends ConsumerState<AvatarPickerScreen> {
  String? _selected;
  bool _saving = false;
  bool _initialized = false;

  bool get _isSignup => widget.source == 'signup';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _selected = ref.read(authProvider)?.avatar;
      _initialized = true;
    }
  }

  Future<void> _importPhoto() async {
    try {
      final path = await ref
          .read(imageStorageProvider)
          .pickImage(folder: 'avatars');
      if (path == null) return;
      setState(() => _selected = path);
    } catch (_) {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        'Impossible d’importer cette photo.',
        error: true,
      );
    }
  }

  Future<void> _save({bool skip = false}) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      if (!skip) {
        await ref.read(authProvider.notifier).updateCurrentProfile(
              avatar: _selected,
            );
      }
      if (!mounted) return;
      if (_isSignup) {
        context.go('/accueil');
      } else {
        context.pop();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackBar.show(
        context,
        'Impossible d’enregistrer l’avatar.',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final user = ref.watch(authProvider);
    final previewText = user?.pseudo ?? '?';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  if (_isSignup)
                    const ShowFlixLogo(fontSize: 24)
                  else
                    SurfaceIconButton(
                      icon: Icons.arrow_back_rounded,
                      onPressed: () => context.pop(),
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: _saving ? null : () => _save(skip: true),
                    child: Text(_isSignup ? 'Passer' : 'Annuler'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
                children: [
                  Text(
                    'Choisissez votre avatar',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.anton(
                      fontSize: 31,
                      height: 1.08,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sélectionnez une photo de profil avant d’accéder à votre liste.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.oswald(
                      fontSize: 13.5,
                      height: 1.45,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        SelectedAvatarRing(
                          size: 138,
                          radius: 24,
                          padding: 3,
                          child: AvatarView(
                            avatar: _selected,
                            fallbackText: previewText,
                            size: 132,
                            radius: 22,
                          ),
                        ),
                        Positioned(
                          right: 2,
                          bottom: 2,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: BrandColors.pink,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: _saving ? null : _importPhoto,
                      icon: const Icon(Icons.photo_camera_outlined, size: 17),
                      label: const Text('Importer une photo'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    'Avatars Ciné & Séries',
                    style: GoogleFonts.oswald(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                      color: palette.secondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final itemWidth =
                          (constraints.maxWidth - 24) / 3;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final avatar in _presetAvatars)
                            GestureDetector(
                              onTap: _saving
                                  ? null
                                  : () => setState(() => _selected = avatar),
                              child: SelectedAvatarRing(
                                selected: _selected == avatar,
                                size: itemWidth,
                                radius: 16,
                                padding: 3,
                                child: AvatarView(
                                  avatar: avatar,
                                  fallbackText: previewText,
                                  size: itemWidth,
                                  radius: 14,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  PrimaryActionButton(
                    label: _isSignup
                        ? 'Accéder à ma liste'
                        : 'Enregistrer l’avatar',
                    icon: Icons.arrow_forward_rounded,
                    loading: _saving,
                    onPressed: () => _save(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

## `lib/screens/auth/login_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/auth_repository.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_fields.dart';
import '../../widgets/auth_widgets.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/showflix_logo.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  UserProfile? _selected;
  bool _rememberMe = false;
  bool _obscure = true;
  bool _submitting = false;
  bool _autoSelected = false;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _selectProfile(UserProfile profile) async {
    setState(() {
      _error = null;
      _passwordController.clear();
      _rememberMe = profile.rememberMe;
      _selected = profile;
      _submitting = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _passwordFocus.requestFocus();
    });
  }

  Future<void> _submitPassword() async {
    final profile = _selected;
    if (profile == null) return;
    final password = _passwordController.text;
    if (password.isEmpty) {
      setState(() => _error = 'Saisissez votre mot de passe.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final authenticated = await ref.read(authProvider.notifier).login(
            profile: profile,
            password: password,
            rememberMe: _rememberMe,
          );
      await ref.read(settingsProvider.notifier).applyFromProfile(authenticated);
      if (!mounted) return;
      context.go('/accueil');
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = 'Connexion impossible. Réessayez.';
      });
    }
  }

  void _backToProfiles() {
    setState(() {
      _selected = null;
      _passwordController.clear();
      _error = null;
      _submitting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final profilesAsync = ref.watch(profilesProvider);

    return Scaffold(
      body: Stack(
        children: [
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AuthHero(asset: 'assets/images/hero_login.jpg'),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 10, 16, 0),
                  child: Row(
                    children: [
                      const ShowFlixLogo(fontSize: 27),
                      const Spacer(),
                      TextButton(
                        onPressed: _submitting
                            ? null
                            : () => context.go('/register'),
                        child: const Text('S’inscrire'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(top: 232),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: palette.background,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(28),
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(24, 26, 24, 28),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: _selected == null
                              ? _buildProfilePicker(profilesAsync)
                              : _buildPasswordStep(_selected!),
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
    );
  }

  Widget _buildProfilePicker(AsyncValue<List<UserProfile>> profilesAsync) {
    final palette = AppPalette.of(context);
    return Column(
      key: const ValueKey('profile-picker'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bon retour',
          style: GoogleFonts.anton(
            fontSize: 34,
            height: 1.05,
            color: palette.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Connectez-vous pour retrouver vos films et séries.',
          style: GoogleFonts.oswald(
            fontSize: 14.5,
            height: 1.45,
            color: palette.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        const AuthDividerLabel('Connectez-vous à votre compte'),
        const SizedBox(height: 22),
        profilesAsync.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (_, __) => _profilesError(),
          data: (profiles) {
            final remembered =
                profiles.where((profile) => profile.rememberMe).toList();
            if (!_autoSelected && remembered.length == 1) {
              _autoSelected = true;
              final profile = remembered.first;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted || _selected != null) return;
                setState(() {
                  _selected = profile;
                  _rememberMe = true;
                });
                _passwordFocus.requestFocus();
              });
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (profiles.isEmpty)
                  _noProfileCard()
                else
                  ProfileChoiceGrid(
                    profiles: profiles,
                    onSelect: _selectProfile,
                    onNew: () => context.go('/register'),
                  ),
                const SizedBox(height: 26),
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Nouveau sur ShowFlix ?',
                        style: GoogleFonts.oswald(
                          fontSize: 13,
                          color: palette.onSurfaceVariant,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go('/register'),
                        child: const Text('Créer un compte'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 12,
                        color: palette.outline,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Vos données restent sur cet appareil',
                        style: GoogleFonts.oswald(
                          fontSize: 11,
                          color: palette.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _noProfileCard() {
    final palette = AppPalette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: palette.secondaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.person_add_alt_1_rounded,
              color: palette.secondary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Aucun profil sur cet appareil',
            style: GoogleFonts.anton(fontSize: 20, color: palette.onSurface),
          ),
          const SizedBox(height: 6),
          Text(
            'Créez votre profil pour commencer votre collection.',
            textAlign: TextAlign.center,
            style: GoogleFonts.oswald(
              fontSize: 13.5,
              color: palette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: PrimaryActionButton(
              label: 'Créer mon profil',
              icon: Icons.arrow_forward_rounded,
              onPressed: () => context.go('/register'),
              height: 46,
            ),
          ),
        ],
      ),
    );
  }

  Widget _profilesError() {
    final palette = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: palette.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Impossible de charger les profils.',
              style: GoogleFonts.oswald(fontSize: 13.5, color: palette.error),
            ),
          ),
          TextButton(
            onPressed: () => ref.invalidate(profilesProvider),
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordStep(UserProfile profile) {
    final palette = AppPalette.of(context);
    return Column(
      key: ValueKey('password-${profile.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: _submitting ? null : _backToProfiles,
          icon: const Icon(Icons.arrow_back_rounded, size: 16),
          label: const Text('Changer de profil'),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
            foregroundColor: palette.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            AvatarView(
              avatar: profile.avatar,
              fallbackText: profile.pseudo,
              size: 64,
              radius: 18,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bon retour,',
                    style: GoogleFonts.oswald(
                      fontSize: 13,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    profile.pseudo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.anton(
                      fontSize: 27,
                      height: 1.1,
                      color: palette.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        AppTextField(
          controller: _passwordController,
          label: 'Mot de passe',
          hint: 'Votre mot de passe',
          obscureText: _obscure,
          autofocus: true,
          focusNode: _passwordFocus,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submitPassword(),
          prefixIcon: Icons.lock_outline_rounded,
          suffix: IconButton(
            onPressed: () => setState(() => _obscure = !_obscure),
            icon: Icon(
              _obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 20,
            ),
          ),
        ),
        const SizedBox(height: 12),
        RememberMeTile(
          value: _rememberMe,
          onChanged: _submitting
              ? (_) {}
              : (value) => setState(() => _rememberMe = value),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: palette.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _error!,
              style: GoogleFonts.oswald(
                fontSize: 12.5,
                color: palette.onErrorContainer,
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        PrimaryActionButton(
          label: 'Se connecter',
          loading: _submitting,
          onPressed: _submitPassword,
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            'Connexion 100 % locale · aucun mot de passe envoyé en ligne',
            textAlign: TextAlign.center,
            style: GoogleFonts.oswald(
              fontSize: 10.5,
              color: palette.outline,
            ),
          ),
        ),
      ],
    );
  }
}

class ProfileChoiceGrid extends StatelessWidget {
  const ProfileChoiceGrid({
    super.key,
    required this.profiles,
    required this.onSelect,
    required this.onNew,
  });

  final List<UserProfile> profiles;
  final ValueChanged<UserProfile> onSelect;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = ((constraints.maxWidth - 28) / 3).clamp(78.0, 104.0);
        return Wrap(
          spacing: 14,
          runSpacing: 18,
          children: [
            for (final profile in profiles)
              ProfileChoiceTile(
                profile: profile,
                width: itemWidth,
                onTap: () => onSelect(profile),
              ),
            ProfileChoiceTile(
              width: itemWidth,
              onTap: onNew,
            ),
          ],
        );
      },
    );
  }
}

class ProfileChoiceTile extends StatelessWidget {
  const ProfileChoiceTile({
    super.key,
    this.profile,
    required this.width,
    required this.onTap,
  });

  final UserProfile? profile;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isNew = profile == null;
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: width,
              height: width,
              decoration: BoxDecoration(
                color: palette.surfaceLowest,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: isNew ? palette.outlineVariant : Colors.transparent,
                ),
                boxShadow: [
                  BoxShadow(
                    color: palette.shadow,
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: isNew
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: palette.surfaceLow,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.add_rounded,
                            color: palette.onSurface,
                            size: 22,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          'Nouveau',
                          style: GoogleFonts.oswald(
                            fontSize: 10.5,
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: AvatarView(
                        avatar: profile!.avatar,
                        fallbackText: profile!.pseudo,
                        size: width,
                        radius: 16,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            isNew ? 'Nouveau' : profile!.pseudo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.oswald(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: palette.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
```

## `lib/screens/auth/register_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/validators.dart';
import '../../data/repositories/auth_repository.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_fields.dart';
import '../../widgets/auth_widgets.dart';
import '../../widgets/showflix_logo.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pseudoController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _pseudoController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final profile = await ref.read(authProvider.notifier).register(
            pseudo: _pseudoController.text,
            password: _passwordController.text,
            rememberMe: _rememberMe,
            darkMode: ref.read(settingsProvider).isDark,
          );
      await ref.read(settingsProvider.notifier).applyFromProfile(profile);
      if (!mounted) return;
      context.go('/avatar?source=signup');
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = 'Création du compte impossible. Réessayez.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Scaffold(
      body: Stack(
        children: [
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AuthHero(
              asset: 'assets/images/hero_register.jpg',
              height: 320,
              alignment: Alignment.topCenter,
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 10, 16, 0),
                  child: Row(
                    children: [
                      const ShowFlixLogo(fontSize: 27),
                      const Spacer(),
                      TextButton(
                        onPressed: _submitting
                            ? null
                            : () => context.go('/login'),
                        child: const Text('Se connecter'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(top: 218),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: palette.background,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(28),
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(24, 26, 24, 30),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Créer un compte',
                                style: GoogleFonts.anton(
                                  fontSize: 33,
                                  height: 1.05,
                                  color: palette.onSurface,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Organisez vos films et séries en quelques secondes.',
                                style: GoogleFonts.oswald(
                                  fontSize: 14.5,
                                  height: 1.45,
                                  color: palette.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 24),
                              AppTextField(
                                controller: _pseudoController,
                                label: 'Prénom ou pseudo',
                                hint: 'Ex. Camille',
                                prefixIcon: Icons.person_outline_rounded,
                                textInputAction: TextInputAction.next,
                                textCapitalization: TextCapitalization.words,
                                validator: Validators.pseudo,
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                controller: _passwordController,
                                label: 'Mot de passe',
                                hint: '6 caractères minimum',
                                prefixIcon: Icons.lock_outline_rounded,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.next,
                                validator: Validators.password,
                                suffix: IconButton(
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 20,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                controller: _confirmController,
                                label: 'Confirmation du mot de passe',
                                hint: 'Retapez votre mot de passe',
                                prefixIcon: Icons.lock_reset_rounded,
                                obscureText: _obscureConfirmation,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _submit(),
                                validator: (value) => Validators.confirmPassword(
                                  value,
                                  _passwordController.text,
                                ),
                                suffix: IconButton(
                                  onPressed: () => setState(
                                    () => _obscureConfirmation =
                                        !_obscureConfirmation,
                                  ),
                                  icon: Icon(
                                    _obscureConfirmation
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 20,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              RememberMeTile(
                                value: _rememberMe,
                                onChanged: _submitting
                                    ? (_) {}
                                    : (value) =>
                                        setState(() => _rememberMe = value),
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.errorContainer,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    _error!,
                                    style: GoogleFonts.oswald(
                                      fontSize: 12.5,
                                      color: palette.onErrorContainer,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 22),
                              PrimaryActionButton(
                                label: 'Commencer sur ShowFlix',
                                icon: Icons.arrow_forward_rounded,
                                loading: _submitting,
                                onPressed: _submit,
                              ),
                              const SizedBox(height: 18),
                              Center(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      'Déjà un compte ?',
                                      style: GoogleFonts.oswald(
                                        fontSize: 13,
                                        color: palette.onSurfaceVariant,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: _submitting
                                          ? null
                                          : () => context.go('/login'),
                                      child: const Text('Se connecter'),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.shield_outlined,
                                      size: 12,
                                      color: palette.outline,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      'Compte local · aucune donnée synchronisée',
                                      style: GoogleFonts.oswald(
                                        fontSize: 10.5,
                                        color: palette.outline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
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
    );
  }
}
```

## `lib/screens/dashboard/dashboard_screen.dart`

```dart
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
import '../../widgets/empty_state.dart';
import '../../widgets/poster_image.dart';
import '../../widgets/section_header.dart';
import '../../widgets/showflix_logo.dart';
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
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
                  children: [
                    const _DashboardHeading(),
                    const SizedBox(height: 40),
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
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
                children: [
                  const _DashboardHeading(),
                  const SizedBox(height: 20),
                  _StatsGrid(data: data),
                  SectionHeader(
                    title: 'Répartition par genre',
                    padding: const EdgeInsets.only(top: 26, bottom: 12),
                  ),
                  _GenreChartCard(data: data),
                  if (data.seriesInProgress.isNotEmpty) ...[
                    SectionHeader(
                      title: 'Séries en cours',
                      trailing: 'Voir les titres',
                      onTrailingTap: () {
                        ref.read(titreQueryProvider.notifier).setSeen(false);
                        context.go('/accueil');
                      },
                    ),
                    _SeriesRow(series: data.seriesInProgress),
                  ],
                  if (data.recentlySeen.isNotEmpty) ...[
                    SectionHeader(
                      title: 'Vus récemment',
                      trailing: 'Tout voir',
                      onTrailingTap: () {
                        ref.read(titreQueryProvider.notifier).setSeen(true);
                        context.go('/accueil');
                      },
                    ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const ShowFlixLogo(fontSize: 25),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: palette.surfaceLow,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: palette.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.insights_rounded,
                    size: 12,
                    color: palette.secondary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'TABLEAU DE BORD',
                    style: GoogleFonts.oswald(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          'Votre cinéma,',
          style: GoogleFonts.anton(
            fontSize: 31,
            height: 1.02,
            color: palette.onSurface,
          ),
        ),
        Text(
          'en chiffres.',
          style: GoogleFonts.anton(
            fontSize: 31,
            height: 1.02,
            color: palette.secondary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Un aperçu de ce que vous avez regardé et de ce qui vous attend.',
          style: GoogleFonts.oswald(
            fontSize: 13,
            height: 1.45,
            color: palette.onSurfaceVariant,
          ),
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
                accent: palette.success,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                label: 'Note moyenne',
                value: data.averageNote == null
                    ? '—'
                    : formatNote(data.averageNote),
                subtitle: 'sur 5 étoiles',
                icon: Icons.star_rounded,
                accent: palette.star,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Temps visionné',
                value: formatTotalDuration(data.watchedMinutes),
                subtitle: 'de films et séries',
                icon: Icons.schedule_rounded,
                accent: palette.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                label: 'À voir',
                value: formatTotalDuration(data.remainingMinutes),
                subtitle: '${data.toSeeCount} titre(s) en attente',
                icon: Icons.hourglass_bottom_rounded,
                accent: palette.secondary,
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
    final total = data.genres.fold<int>(0, (sum, genre) => sum + genre.count);

    return SectionCard(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(
        children: [
          SizedBox(
            height: 178,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 3,
                    centerSpaceRadius: 56,
                    startDegreeOffset: -90,
                    borderData: FlBorderData(show: false),
                    sections: [
                      for (final genre in data.genres)
                        PieChartSectionData(
                          value: genre.count.toDouble(),
                          color: genre.color,
                          radius: 22,
                          showTitle: false,
                        ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$total',
                      style: GoogleFonts.anton(
                        fontSize: 32,
                        height: 1,
                        color: palette.onSurface,
                      ),
                    ),
                    Text(
                      'GENRES',
                      style: GoogleFonts.oswald(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (data.genres.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Ajoutez des genres à vos titres pour voir la répartition.',
                textAlign: TextAlign.center,
                style: GoogleFonts.oswald(
                  fontSize: 12.5,
                  color: palette.outline,
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                children: [
                  for (final genre in data.genres)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: genre.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              genre.genre,
                              style: GoogleFonts.oswald(
                                fontSize: 13,
                                color: palette.onSurface,
                              ),
                            ),
                          ),
                          Text(
                            '${genre.count}',
                            style: GoogleFonts.oswald(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: palette.onSurface,
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 44,
                            child: Text(
                              '${genre.percentage.toStringAsFixed(0)} %',
                              textAlign: TextAlign.right,
                              style: GoogleFonts.oswald(
                                fontSize: 11.5,
                                color: palette.onSurfaceVariant,
                              ),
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
    );
  }
}

class _SeriesRow extends StatelessWidget {
  const _SeriesRow({required this.series});

  final List<Titre> series;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 214,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: series.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final titre = series[index];
          return _SeriesCard(titre: titre);
        },
      ),
    );
  }
}

class _SeriesCard extends StatelessWidget {
  const _SeriesCard({required this.titre});

  final Titre titre;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return SizedBox(
      width: 128,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            if (titre.id != null) context.push('/titre/${titre.id}');
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: SizedBox(
                  width: 128,
                  height: 164,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      PosterImage(
                        path: titre.imagePath,
                        title: titre.nom,
                      ),
                      Positioned(
                        left: 7,
                        top: 7,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: palette.surfaceLowest.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            titre.progressLabel,
                            style: GoogleFonts.oswald(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: palette.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                titre.nom,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.oswald(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                  color: palette.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${titre.annee} · ${titre.plateforme}',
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
      color: palette.surfaceLowest,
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
                  child: PosterImage(
                    path: titre.imagePath,
                    title: titre.nom,
                  ),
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
              Icon(Icons.movie_filter_outlined, size: 18, color: palette.primary),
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
```

## `lib/screens/lists/shared_list_detail_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/formatters.dart';
import '../../core/text_utils.dart';
import '../../data/models/shared_list.dart';
import '../../data/models/titre.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/social_providers.dart';
import '../../providers/titres_provider.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/poster_image.dart';
import '../../widgets/star_rating.dart';

class SharedListDetailScreen extends ConsumerWidget {
  const SharedListDetailScreen({super.key, required this.listId});

  final int listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final detailAsync = ref.watch(sharedListDetailProvider(listId));

    return detailAsync.when(
      loading: () => Scaffold(
        backgroundColor: palette.background,
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Scaffold(
        backgroundColor: palette.background,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        body: EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Liste indisponible',
          message: 'Impossible de charger cette liste.',
          actionLabel: 'Réessayer',
          actionIcon: Icons.refresh_rounded,
          onAction: () => ref.invalidate(sharedListDetailProvider(listId)),
        ),
      ),
      data: (detail) {
        if (detail == null) {
          return Scaffold(
            backgroundColor: palette.background,
            appBar: AppBar(
              leading: IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            body: const EmptyState(
              icon: Icons.folder_off_outlined,
              title: 'Liste introuvable',
              message: 'Cette liste a peut-être été supprimée.',
            ),
          );
        }
        return _ListDetailBody(detail: detail);
      },
    );
  }
}

class _ListDetailBody extends ConsumerWidget {
  const _ListDetailBody({required this.detail});

  final SharedListDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final list = detail.list;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          list.nom,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (detail.isOwner)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (value) {
                switch (value) {
                  case 'add':
                    _openAddTitles(context, ref);
                  case 'visibility':
                    _toggleVisibility(context, ref);
                  case 'delete':
                    _deleteList(context, ref);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'add',
                  child: Text('Ajouter des titres'),
                ),
                PopupMenuItem(
                  value: 'visibility',
                  child: Text(
                    list.isPublic ? 'Rendre privée' : 'Partager avec mes amis',
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(
                    'Supprimer la liste',
                    style: TextStyle(color: palette.error),
                  ),
                ),
              ],
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: palette.surfaceLowest,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AvatarView(
                      avatar: detail.owner.avatar,
                      fallbackText: detail.owner.pseudo,
                      size: 42,
                      radius: 21,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            detail.isOwner
                                ? 'Ma liste'
                                : 'Liste de ${detail.owner.pseudo}',
                            style: GoogleFonts.oswald(
                              fontSize: 12,
                              color: palette.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            '${formatCount(detail.items.length, 'titre')} · '
                            '${list.isPublic ? 'Partagée' : 'Privée'}',
                            style: GoogleFonts.oswald(
                              fontSize: 11,
                              color: palette.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: detail.isOwner
                            ? palette.primary.withValues(alpha: 0.14)
                            : palette.surfaceLow,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        detail.isOwner ? 'PROPRIÉTAIRE' : 'LECTURE SEULE',
                        style: GoogleFonts.oswald(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                          color: detail.isOwner
                              ? palette.primary
                              : palette.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                if (list.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    list.description,
                    style: GoogleFonts.oswald(
                      fontSize: 13,
                      height: 1.45,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  'Créée le ${formatFrenchDate(list.createdAt)}',
                  style: GoogleFonts.oswald(
                    fontSize: 10.5,
                    color: palette.outline,
                  ),
                ),
                if (!detail.isOwner) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryActionButton(
                      label: 'Importer toute la liste',
                      icon: Icons.download_rounded,
                      height: 46,
                      onPressed: () => _importAll(context, ref),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (detail.items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 30),
              child: EmptyState(
                icon: Icons.playlist_add_rounded,
                title: 'Liste vide',
                message: detail.isOwner
                    ? 'Ajoutez des titres de votre collection à cette sélection.'
                    : 'Cette liste ne contient encore aucun titre.',
                actionLabel: detail.isOwner ? 'Ajouter des titres' : null,
                onAction: detail.isOwner
                    ? () => _openAddTitles(context, ref)
                    : null,
              ),
            )
          else ...[
            const SizedBox(height: 16),
            for (final item in detail.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _SharedItemTile(
                  item: item,
                  isOwner: detail.isOwner,
                  onRemove: () => _removeItem(context, ref, item),
                  onImport: () => _importItem(context, ref, item.titre),
                ),
              ),
            if (detail.isOwner) ...[
              const SizedBox(height: 8),
              SecondaryActionButton(
                label: 'Ajouter des titres',
                icon: Icons.playlist_add_rounded,
                onPressed: () => _openAddTitles(context, ref),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _openAddTitles(BuildContext context, WidgetRef ref) async {
    final listId = detail.list.id ?? 0;
    final existing = detail.items.map((item) => item.titre.nom).toSet();
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AddTitlesSheet(
        listId: listId,
        existingNames: existing,
      ),
    );
    ref.invalidate(sharedListDetailProvider(listId));
    ref.invalidate(mySharedListsProvider);
    if (added == true && context.mounted) {
      AppSnackBar.show(context, 'Titres ajoutés à la liste.');
    }
  }

  Future<void> _toggleVisibility(BuildContext context, WidgetRef ref) async {
    final list = detail.list;
    await ref.read(sharedListRepositoryProvider).update(
          list.copyWith(isPublic: !list.isPublic),
        );
    ref.invalidate(sharedListDetailProvider(list.id ?? 0));
    ref.invalidate(mySharedListsProvider);
    ref.invalidate(sharedWithMeProvider);
    if (!context.mounted) return;
    AppSnackBar.show(
      context,
      list.isPublic ? 'Liste rendue privée.' : 'Liste partagée avec vos amis.',
    );
  }

  Future<void> _deleteList(BuildContext context, WidgetRef ref) async {
    final list = detail.list;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Supprimer cette liste ?',
      message:
          '« ${list.nom} » et ses ${detail.items.length} titre(s) seront définitivement supprimés.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed || list.id == null || !context.mounted) return;
    await ref
        .read(sharedListRepositoryProvider)
        .delete(list.id!, list.ownerId);
    ref.invalidate(mySharedListsProvider);
    ref.invalidate(sharedWithMeProvider);
    if (!context.mounted) return;
    AppSnackBar.show(context, 'Liste supprimée.');
    context.pop();
  }

  Future<void> _removeItem(
    BuildContext context,
    WidgetRef ref,
    SharedListItem item,
  ) async {
    if (item.id == null) return;
    await ref.read(sharedListRepositoryProvider).removeItem(item.id!);
    ref.invalidate(sharedListDetailProvider(detail.list.id ?? 0));
    ref.invalidate(mySharedListsProvider);
    if (!context.mounted) return;
    AppSnackBar.show(context, 'Titre retiré de la liste.');
  }

  Future<void> _importItem(
    BuildContext context,
    WidgetRef ref,
    Titre titre,
  ) async {
    final imported =
        await ref.read(titresProvider.notifier).importTitre(titre);
    if (!context.mounted) return;
    AppSnackBar.show(
      context,
      imported
          ? '« ${titre.nom} » importé dans votre collection.'
          : '« ${titre.nom} » est déjà dans votre collection.',
      error: !imported,
    );
  }

  Future<void> _importAll(BuildContext context, WidgetRef ref) async {
    final user = ref.read(authProvider);
    if (user?.id == null) return;
    final imported = await ref
        .read(sharedListRepositoryProvider)
        .importAll(detail: detail, userId: user!.id!);
    ref.invalidate(titresProvider);
    if (!context.mounted) return;
    AppSnackBar.show(
      context,
      imported == 0
          ? 'Tous les titres de cette liste sont déjà dans votre collection.'
          : '$imported titre(s) importé(s) dans votre collection.',
      error: imported == 0,
    );
  }
}

class _SharedItemTile extends StatelessWidget {
  const _SharedItemTile({
    required this.item,
    required this.isOwner,
    required this.onRemove,
    required this.onImport,
  });

  final SharedListItem item;
  final bool isOwner;
  final VoidCallback onRemove;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final titre = item.titre;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              width: 44,
              height: 64,
              child: PosterImage(
                path: titre.imagePath,
                title: titre.nom,
              ),
            ),
          ),
          const SizedBox(width: 10),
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
                const SizedBox(height: 2),
                Text(
                  '${titre.typeLabel} · ${titre.annee} · ${titre.durationLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.oswald(
                    fontSize: 10.5,
                    color: palette.onSurfaceVariant,
                  ),
                ),
                if (titre.vu && titre.note != null) ...[
                  const SizedBox(height: 4),
                  RatingPill(note: titre.note!, compact: true),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: isOwner ? onRemove : onImport,
            tooltip: isOwner ? 'Retirer' : 'Importer',
            icon: Icon(
              isOwner ? Icons.close_rounded : Icons.download_rounded,
              size: 19,
              color: isOwner ? palette.error : palette.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTitlesSheet extends ConsumerStatefulWidget {
  const _AddTitlesSheet({
    required this.listId,
    required this.existingNames,
  });

  final int listId;
  final Set<String> existingNames;

  @override
  ConsumerState<_AddTitlesSheet> createState() => _AddTitlesSheetState();
}

class _AddTitlesSheetState extends ConsumerState<_AddTitlesSheet> {
  final _searchController = TextEditingController();
  final _added = <String>{};
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final titlesAsync = ref.watch(titresProvider);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ajouter des titres',
                  style: GoogleFonts.anton(
                    fontSize: 24,
                    color: palette.onSurface,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(_added.isNotEmpty),
                child: Text(
                  _added.isEmpty ? 'Fermer' : 'Terminer (${_added.length})',
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Choisissez des titres de votre collection personnelle.',
            style: GoogleFonts.oswald(
              fontSize: 12,
              color: palette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            style: GoogleFonts.oswald(fontSize: 13.5),
            decoration: InputDecoration(
              hintText: 'Rechercher dans ma collection…',
              prefixIcon: const Icon(Icons.search_rounded, size: 19),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded, size: 17),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: titlesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => Text(
                'Impossible de charger votre collection.',
                style: GoogleFonts.oswald(color: palette.error),
              ),
              data: (titles) {
                final filtered = titles.where((titre) {
                  if (_query.trim().isEmpty) return true;
                  return matchesQuery(titre.nom, _query);
                }).toList();
                if (titles.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Votre collection est vide. Ajoutez d’abord des titres.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.oswald(
                        fontSize: 13,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                if (filtered.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Aucun titre ne correspond à « $_query ».',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.oswald(
                        fontSize: 13,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final titre = filtered[index];
                    final alreadyInList = widget.existingNames.contains(titre.nom) ||
                        _added.contains(titre.nom);
                    return Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: palette.surfaceLow,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: SizedBox(
                              width: 34,
                              height: 50,
                              child: PosterImage(
                                path: titre.imagePath,
                                title: titre.nom,
                              ),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  titre.nom,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.oswald(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: palette.onSurface,
                                  ),
                                ),
                                Text(
                                  '${titre.typeLabel} · ${titre.annee}',
                                  style: GoogleFonts.oswald(
                                    fontSize: 10,
                                    color: palette.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          alreadyInList
                              ? Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.check_rounded,
                                        size: 14,
                                        color: palette.success,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        'Ajouté',
                                        style: GoogleFonts.oswald(
                                          fontSize: 10,
                                          color: palette.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : IconButton(
                                  onPressed: () async {
                                    await ref
                                        .read(sharedListRepositoryProvider)
                                        .addTitre(
                                          listId: widget.listId,
                                          titre: titre,
                                        );
                                    if (!mounted) return;
                                    setState(() => _added.add(titre.nom));
                                    ref.invalidate(
                                      sharedListDetailProvider(widget.listId),
                                    );
                                    ref.invalidate(mySharedListsProvider);
                                  },
                                  icon: Icon(
                                    Icons.add_circle_outline_rounded,
                                    size: 21,
                                    color: palette.primary,
                                  ),
                                ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
```

## `lib/screens/lists/shared_lists_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/formatters.dart';
import '../../data/models/shared_list.dart';
import '../../providers/app_providers.dart';
import '../../providers/social_providers.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/shared_list_dialogs.dart';

class SharedListsScreen extends ConsumerWidget {
  const SharedListsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: palette.background,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Listes partagées'),
          bottom: TabBar(
            labelColor: palette.onSurface,
            unselectedLabelColor: palette.onSurfaceVariant,
            indicatorColor: palette.secondary,
            indicatorWeight: 2.4,
            labelStyle: GoogleFonts.oswald(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: GoogleFonts.oswald(fontSize: 13.5),
            tabs: const [
              Tab(text: 'Mes listes'),
              Tab(text: 'Partagées avec moi'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _createList(context, ref),
          backgroundColor: palette.primaryContainer,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded, size: 20),
          label: const Text('Nouvelle liste'),
        ),
        body: TabBarView(
          children: [
            _MyListsTab(onCreate: () => _createList(context, ref)),
            const _ReceivedListsTab(),
          ],
        ),
      ),
    );
  }

  Future<void> _createList(BuildContext context, WidgetRef ref) async {
    final list = await showCreateSharedListDialog(context, ref);
    if (list == null || !context.mounted) return;
    ref.invalidate(mySharedListsProvider);
    AppSnackBar.show(context, 'Liste « ${list.nom} » créée.');
    if (list.id != null) context.push('/liste/${list.id}');
  }
}

class _MyListsTab extends ConsumerWidget {
  const _MyListsTab({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final listsAsync = ref.watch(mySharedListsProvider);

    return listsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => EmptyState(
        icon: Icons.error_outline_rounded,
        title: 'Listes indisponibles',
        message: 'Impossible de charger vos listes partagées.',
        actionLabel: 'Réessayer',
        actionIcon: Icons.refresh_rounded,
        onAction: () => ref.invalidate(mySharedListsProvider),
      ),
      data: (lists) {
        if (lists.isEmpty) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 100),
            children: [
              const SizedBox(height: 60),
              EmptyState(
                icon: Icons.folder_shared_outlined,
                title: 'Aucune liste partagée',
                message:
                    'Créez des sélections de films et séries à partager avec vos '
                    'amis. Ils pourront les consulter et importer les titres.',
                actionLabel: 'Créer ma première liste',
                onAction: onCreate,
              ),
            ],
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(mySharedListsProvider),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            itemCount: lists.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final list = lists[index];
              return _ListCard(
                list: list,
                menu: PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    size: 19,
                    color: palette.onSurfaceVariant,
                  ),
                  onSelected: (value) {
                    if (value == 'visibility') {
                      _toggleVisibility(context, ref, list);
                    } else if (value == 'delete') {
                      _deleteList(context, ref, list);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'visibility',
                      child: Text(
                        list.isPublic
                            ? 'Rendre privée'
                            : 'Partager avec mes amis',
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        'Supprimer la liste',
                        style: TextStyle(color: palette.error),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _toggleVisibility(
    BuildContext context,
    WidgetRef ref,
    SharedList list,
  ) async {
    await ref.read(sharedListRepositoryProvider).update(
          list.copyWith(isPublic: !list.isPublic),
        );
    ref.invalidate(mySharedListsProvider);
    if (!context.mounted) return;
    AppSnackBar.show(
      context,
      list.isPublic ? 'Liste rendue privée.' : 'Liste partagée.',
    );
  }

  Future<void> _deleteList(
    BuildContext context,
    WidgetRef ref,
    SharedList list,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Supprimer cette liste ?',
      message:
          '« ${list.nom} » et ses ${list.itemCount} titre(s) seront définitivement supprimés.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed || list.id == null || !context.mounted) return;
    await ref
        .read(sharedListRepositoryProvider)
        .delete(list.id!, list.ownerId);
    ref.invalidate(mySharedListsProvider);
    ref.invalidate(sharedWithMeProvider);
    if (!context.mounted) return;
    AppSnackBar.show(context, 'Liste supprimée.');
  }
}

class _ReceivedListsTab extends ConsumerWidget {
  const _ReceivedListsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final listsAsync = ref.watch(sharedWithMeProvider);

    return listsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => EmptyState(
        icon: Icons.error_outline_rounded,
        title: 'Listes indisponibles',
        message: 'Impossible de charger les listes de vos amis.',
        actionLabel: 'Réessayer',
        actionIcon: Icons.refresh_rounded,
        onAction: () => ref.invalidate(sharedWithMeProvider),
      ),
      data: (lists) {
        if (lists.isEmpty) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 100),
            children: const [
              SizedBox(height: 60),
              EmptyState(
                icon: Icons.people_outline_rounded,
                title: 'Rien à afficher',
                message:
                    'Ajoutez des amis depuis votre profil pour voir les listes '
                    'qu’ils partagent avec vous.',
              ),
            ],
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(sharedWithMeProvider),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            itemCount: lists.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final list = lists[index];
              return Container(
                decoration: BoxDecoration(
                  color: palette.surfaceLowest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: palette.outlineVariant),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    if (list.id != null) context.push('/liste/${list.id}');
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AvatarView(
                              avatar: list.ownerAvatar,
                              fallbackText: list.ownerPseudo ?? '?',
                              size: 34,
                              radius: 17,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    list.nom,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.oswald(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: palette.onSurface,
                                    ),
                                  ),
                                  Text(
                                    'Par ${list.ownerPseudo ?? 'un ami'}',
                                    style: GoogleFonts.oswald(
                                      fontSize: 10.5,
                                      color: palette.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 19,
                              color: palette.outline,
                            ),
                          ],
                        ),
                        if (list.description.trim().isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            list.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.oswald(
                              fontSize: 12,
                              height: 1.4,
                              color: palette.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.local_movies_outlined,
                              size: 14,
                              color: palette.outline,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              formatCount(list.itemCount, 'titre'),
                              style: GoogleFonts.oswald(
                                fontSize: 10.5,
                                color: palette.outline,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'LECTURE SEULE',
                              style: GoogleFonts.oswald(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.6,
                                color: palette.secondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.list, required this.menu});

  final SharedList list;
  final Widget menu;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (list.id != null) context.push('/liste/${list.id}');
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      palette.primary.withValues(alpha: 0.22),
                      palette.secondary.withValues(alpha: 0.18),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.playlist_play_rounded,
                  color: palette.primary,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      list.nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.oswald(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: palette.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      list.description.trim().isEmpty
                          ? 'Créée le ${formatShortDate(list.createdAt)}'
                          : list.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.oswald(
                        fontSize: 10.5,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          list.isPublic
                              ? Icons.public_rounded
                              : Icons.lock_outline_rounded,
                          size: 11,
                          color: list.isPublic
                              ? palette.success
                              : palette.outline,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          list.isPublic ? 'Partagée' : 'Privée',
                          style: GoogleFonts.oswald(
                            fontSize: 9.5,
                            color: list.isPublic
                                ? palette.success
                                : palette.outline,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '· ${formatCount(list.itemCount, 'titre')}',
                          style: GoogleFonts.oswald(
                            fontSize: 9.5,
                            color: palette.outline,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              menu,
            ],
          ),
        ),
      ),
    );
  }
}
```

## `lib/screens/profile/account_stats_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/social_providers.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/info_row.dart';
import '../../widgets/section_header.dart';

class AccountStatsScreen extends ConsumerWidget {
  const AccountStatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final user = ref.watch(authProvider);
    final dashboard = ref.watch(dashboardProvider).value;
    final friendsCount = ref.watch(friendsCountProvider).value ?? 0;
    final listsCount = ref.watch(mySharedListsProvider).value?.length ?? 0;

    final days = user == null
        ? 0
        : DateTime.now().difference(user.createdAt).inDays;
    final totalMinutes = dashboard == null
        ? 0
        : dashboard.watchedMinutes + dashboard.remainingMinutes;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Statistiques du compte'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
        children: [
          Row(
            children: [
              AvatarView(
                avatar: user?.avatar,
                fallbackText: user?.pseudo ?? '?',
                size: 56,
                radius: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.pseudo ?? 'Profil',
                      style: GoogleFonts.anton(
                        fontSize: 24,
                        height: 1.1,
                        color: palette.onSurface,
                      ),
                    ),
                    Text(
                      user == null
                          ? ''
                          : 'Inscrit le ${formatFrenchDate(user.createdAt)}',
                      style: GoogleFonts.oswald(
                        fontSize: 11.5,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: palette.surfaceLow,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: palette.outlineVariant),
                ),
                child: Text(
                  '100 % LOCAL',
                  style: GoogleFonts.oswald(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          SectionHeader(title: 'Ma collection'),
          SectionCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.movie_filter_outlined,
                  label: 'Titres enregistrés',
                  value: '${dashboard?.totalCount ?? 0}',
                ),
                InfoRow(
                  icon: Icons.done_all_rounded,
                  label: 'Films et séries vus',
                  value: '${dashboard?.seenCount ?? 0}',
                ),
                InfoRow(
                  icon: Icons.bookmark_border_rounded,
                  label: 'En attente',
                  value: '${dashboard?.toSeeCount ?? 0}',
                ),
                InfoRow(
                  icon: Icons.star_rounded,
                  label: 'Note moyenne',
                  value: dashboard?.averageNote == null
                      ? '—'
                      : '${formatNote(dashboard!.averageNote)} / 5',
                ),
                InfoRow(
                  icon: Icons.schedule_rounded,
                  label: 'Temps visionné',
                  value: formatTotalDuration(dashboard?.watchedMinutes ?? 0),
                  showDivider: false,
                ),
              ],
            ),
          ),
          SectionHeader(title: 'Temps & partage'),
          SectionCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.hourglass_bottom_rounded,
                  label: 'Temps restant à voir',
                  value: formatTotalDuration(dashboard?.remainingMinutes ?? 0),
                ),
                InfoRow(
                  icon: Icons.av_timer_rounded,
                  label: 'Durée totale de la collection',
                  value: formatTotalDuration(totalMinutes),
                ),
                InfoRow(
                  icon: Icons.folder_shared_outlined,
                  label: 'Listes partagées',
                  value: '$listsCount',
                ),
                InfoRow(
                  icon: Icons.people_outline_rounded,
                  label: 'Amis',
                  value: '$friendsCount',
                ),
                InfoRow(
                  icon: Icons.cake_outlined,
                  label: 'Ancienneté du compte',
                  value: days <= 0
                      ? 'Aujourd’hui'
                      : formatCount(days, 'jour'),
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.surfaceLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.outlineVariant),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 19,
                  color: palette.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Toutes ces statistiques sont calculées sur votre appareil à '
                    'partir de vos titres. Aucun serveur, aucun compte en ligne, '
                    'aucune synchronisation.',
                    style: GoogleFonts.oswald(
                      fontSize: 12,
                      height: 1.5,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

## `lib/screens/profile/friend_profile_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/formatters.dart';
import '../../data/models/shared_list.dart';
import '../../data/models/titre.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/social_providers.dart';
import '../../providers/titres_provider.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/poster_image.dart';
import '../../widgets/section_header.dart';
import '../../widgets/star_rating.dart';

class FriendProfileScreen extends ConsumerWidget {
  const FriendProfileScreen({super.key, required this.friendId});

  final int friendId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final profileAsync = ref.watch(friendProfileProvider(friendId));

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Profil ami'),
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Profil introuvable',
          message: 'Ce profil n’existe plus sur cet appareil.',
          actionLabel: 'Retour',
          actionIcon: Icons.arrow_back_rounded,
          onAction: () => context.pop(),
        ),
        data: (data) {
          if (data == null) {
            return EmptyState(
              icon: Icons.person_off_outlined,
              title: 'Profil introuvable',
              message: 'Ce profil n’existe plus sur cet appareil.',
              actionLabel: 'Retour',
              actionIcon: Icons.arrow_back_rounded,
              onAction: () => context.pop(),
            );
          }
          return _FriendBody(data: data);
        },
      ),
    );
  }
}

class _FriendBody extends ConsumerWidget {
  const _FriendBody({required this.data});

  final FriendProfileData data;

  int get friendId => data.profile.id ?? 0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final profile = data.profile;
    final titles = data.titles;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
      children: [
        Center(
          child: Column(
            children: [
              AvatarView(
                avatar: profile.avatar,
                fallbackText: profile.pseudo,
                size: 92,
                radius: 46,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      profile.pseudo,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.anton(
                        fontSize: 30,
                        height: 1.05,
                        color: palette.onSurface,
                      ),
                    ),
                  ),
                  if (data.isFriend) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: palette.successContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_rounded,
                            size: 11,
                            color: palette.success,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Ami',
                            style: GoogleFonts.oswald(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: palette.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                profile.memberSinceLabel,
                style: GoogleFonts.oswald(
                  fontSize: 12,
                  color: palette.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  profile.bio.trim().isEmpty
                      ? 'Ce profil n’a pas encore de bio.'
                      : profile.bio,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.oswald(
                    fontSize: 13,
                    height: 1.45,
                    color: profile.bio.trim().isEmpty
                        ? palette.outline
                        : palette.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (data.isFriend)
                SizedBox(
                  width: 190,
                  child: SecondaryActionButton(
                    label: 'Retirer de mes amis',
                    icon: Icons.person_remove_outlined,
                    height: 42,
                    onPressed: () => _removeFriend(context, ref),
                  ),
                )
              else
                SizedBox(
                  width: 190,
                  child: PrimaryActionButton(
                    label: 'Ajouter en ami',
                    icon: Icons.person_add_alt_1_rounded,
                    height: 42,
                    onPressed: () => _addFriend(context, ref),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(
            color: palette.surfaceLowest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.outlineVariant),
          ),
          child: Row(
            children: [
              _FriendStat(
                value: '${titles.length}',
                label: profile.isPublic ? 'Titres' : 'Privé',
              ),
              _statDivider(palette),
              _FriendStat(
                value: '${data.sharedLists.length}',
                label: 'Listes',
              ),
              _statDivider(palette),
              _FriendStat(
                value: '${data.sharedTitlesCount}',
                label: 'Partagés',
              ),
            ],
          ),
        ),
        if (!profile.isPublic)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.surfaceLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 20,
                    color: palette.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Cette collection est privée. '
                      'Seules les listes partagées sont visibles.',
                      style: GoogleFonts.oswald(
                        fontSize: 12.5,
                        height: 1.45,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (profile.isPublic) ...[
          SectionHeader(title: 'Sa collection'),
          if (titles.isEmpty)
            _emptyBlock(
              context,
              palette,
              Icons.movie_outlined,
              'Aucun titre pour le moment.',
            )
          else
            for (final titre in titles.take(6))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _FriendTitleTile(
                  titre: titre,
                  onTap: () => _showTitleSheet(context, ref, titre),
                  onImport: () => _import(context, ref, titre),
                ),
              ),
          if (titles.length > 6)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '+ ${titles.length - 6} autres titres dans sa collection',
                style: GoogleFonts.oswald(
                  fontSize: 11,
                  color: palette.outline,
                ),
              ),
            ),
        ],
        SectionHeader(title: 'Listes partagées'),
        if (data.sharedLists.isEmpty)
          _emptyBlock(
            context,
            palette,
            Icons.folder_shared_outlined,
            'Aucune liste partagée par ce profil.',
          )
        else
          for (final list in data.sharedLists)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _FriendListTile(list: list),
            ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            'Les listes d’un ami sont en lecture seule.',
            style: GoogleFonts.oswald(
              fontSize: 10.5,
              color: palette.outline,
            ),
          ),
        ),
      ],
    );
  }

  Widget _statDivider(AppPalette palette) {
    return Container(
      width: 1,
      height: 38,
      color: palette.outlineVariant,
    );
  }

  Widget _emptyBlock(
    BuildContext context,
    AppPalette palette,
    IconData icon,
    String message,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22, color: palette.outline),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.oswald(
              fontSize: 12.5,
              color: palette.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addFriend(BuildContext context, WidgetRef ref) async {
    final me = ref.read(authProvider);
    if (me?.id == null) return;
    await ref.read(friendRepositoryProvider).addFriend(me!.id!, friendId);
    ref.invalidate(friendProfileProvider(friendId));
    ref.invalidate(friendsProvider);
    ref.invalidate(friendSuggestionsProvider);
    ref.invalidate(friendsCountProvider);
    if (!context.mounted) return;
    AppSnackBar.show(context, 'Amitié ajoutée.');
  }

  Future<void> _removeFriend(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Retirer cet ami ?',
      message:
          'Vous ne verrez plus ses listes partagées. Vous pourrez le ré-ajouter plus tard.',
      confirmLabel: 'Retirer',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final me = ref.read(authProvider);
    if (me?.id == null) return;
    await ref.read(friendRepositoryProvider).removeFriend(me!.id!, friendId);
    ref.invalidate(friendProfileProvider(friendId));
    ref.invalidate(friendsProvider);
    ref.invalidate(friendSuggestionsProvider);
    ref.invalidate(friendsCountProvider);
    if (!context.mounted) return;
    AppSnackBar.show(context, 'Amitié retirée.');
  }

  Future<void> _import(
    BuildContext context,
    WidgetRef ref,
    Titre titre,
  ) async {
    final imported =
        await ref.read(titresProvider.notifier).importTitre(titre);
    if (!context.mounted) return;
    AppSnackBar.show(
      context,
      imported
          ? '« ${titre.nom} » importé dans votre collection.'
          : '« ${titre.nom} » est déjà dans votre collection.',
      error: !imported,
    );
  }

  Future<void> _showTitleSheet(
    BuildContext context,
    WidgetRef ref,
    Titre titre,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final palette = AppPalette.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 80,
                        height: 120,
                        child: PosterImage(
                          path: titre.imagePath,
                          title: titre.nom,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            titre.nom,
                            style: GoogleFonts.anton(
                              fontSize: 23,
                              height: 1.08,
                              color: palette.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            titre.subtitle,
                            style: GoogleFonts.oswald(
                              fontSize: 12,
                              color: palette.onSurfaceVariant,
                            ),
                          ),
                          if (titre.vu && titre.note != null) ...[
                            const SizedBox(height: 8),
                            RatingPill(note: titre.note!),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                if (titre.synopsis.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    titre.synopsis,
                    maxLines: 6,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.oswald(
                      fontSize: 13,
                      height: 1.5,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: PrimaryActionButton(
                    label: 'Importer dans ma collection',
                    icon: Icons.download_rounded,
                    height: 48,
                    onPressed: () async {
                      Navigator.of(sheetContext).pop();
                      await _import(context, ref, titre);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FriendStat extends StatelessWidget {
  const _FriendStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.anton(
                fontSize: 20,
                height: 1,
                color: palette.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.oswald(
                fontSize: 10,
                color: palette.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FriendTitleTile extends StatelessWidget {
  const _FriendTitleTile({
    required this.titre,
    required this.onTap,
    required this.onImport,
  });

  final Titre titre;
  final VoidCallback onTap;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: palette.surfaceLowest,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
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
                  width: 40,
                  height: 58,
                  child: PosterImage(
                    path: titre.imagePath,
                    title: titre.nom,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titre.nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.oswald(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: palette.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${titre.typeLabel} · ${titre.annee}',
                      style: GoogleFonts.oswald(
                        fontSize: 10.5,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onImport,
                tooltip: 'Importer',
                icon: Icon(
                  Icons.download_rounded,
                  size: 19,
                  color: palette.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FriendListTile extends StatelessWidget {
  const _FriendListTile({required this.list});

  final SharedList list;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: palette.surfaceLowest,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          if (list.id != null) context.push('/liste/${list.id}');
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: palette.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: palette.secondaryContainer,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.playlist_play_rounded,
                  size: 20,
                  color: palette.secondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      list.nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.oswald(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: palette.onSurface,
                      ),
                    ),
                    Text(
                      '${formatCount(list.itemCount, 'titre')}'
                      '${list.description.trim().isEmpty ? '' : ' · ${list.description}'}',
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
              Icon(
                Icons.chevron_right_rounded,
                size: 19,
                color: palette.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

## `lib/screens/profile/profile_edit_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/validators.dart';
import '../../data/repositories/auth_repository.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_fields.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/section_header.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pseudoController = TextEditingController();
  final _bioController = TextEditingController();

  bool _initialized = false;
  bool _saving = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = ref.read(authProvider);
      _pseudoController.text = user?.pseudo ?? '';
      _bioController.text = user?.bio ?? '';
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _pseudoController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).updateCurrentProfile(
            pseudo: _pseudoController.text,
            bio: _bioController.text.trim(),
          );
      if (!mounted) return;
      AppSnackBar.show(context, 'Profil mis à jour.');
      context.pop();
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Impossible de mettre à jour le profil.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final user = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: const Text('Modifier le profil'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            Center(
              child: Column(
                children: [
                  AvatarView(
                    avatar: user?.avatar,
                    fallbackText: user?.pseudo ?? '?',
                    size: 104,
                    radius: 52,
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: () => context.push('/avatar?source=settings'),
                    icon: const Icon(Icons.photo_camera_outlined, size: 17),
                    label: const Text('Changer la photo'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: _pseudoController,
              label: 'Pseudonyme',
              hint: 'Votre prénom ou pseudo',
              prefixIcon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              validator: Validators.pseudo,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _bioController,
              label: 'Bio (optionnelle)',
              hint: 'Vos genres préférés, votre rituel cinéma…',
              maxLines: 4,
              minLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: palette.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _error!,
                  style: GoogleFonts.oswald(
                    fontSize: 12.5,
                    color: palette.onErrorContainer,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 22),
            PrimaryActionButton(
              label: 'Enregistrer',
              icon: Icons.check_rounded,
              loading: _saving,
              onPressed: _save,
            ),
            const SizedBox(height: 20),
            const SectionLabel('À propos du profil'),
            SectionCard(
              child: Text(
                'Votre pseudonyme et votre bio sont visibles par les autres '
                'profils de cet appareil. Aucune donnée n’est envoyée en ligne.',
                style: GoogleFonts.oswald(
                  fontSize: 13,
                  height: 1.5,
                  color: palette.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

## `lib/screens/profile/profile_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/formatters.dart';
import '../../data/models/shared_list.dart';
import '../../data/models/user_profile.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/social_providers.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/section_header.dart';
import '../../widgets/shared_list_dialogs.dart';
import '../../widgets/showflix_logo.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final user = ref.watch(authProvider);
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final dashboard = ref.watch(dashboardProvider).value;
    final friendsAsync = ref.watch(friendsProvider);
    final listsAsync = ref.watch(mySharedListsProvider);
    final favoriteGenre =
        dashboard == null || dashboard.genres.isEmpty
            ? null
            : dashboard.genres.first.genre;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          children: [
            Row(
              children: [
                const ShowFlixLogo(fontSize: 24),
                const Spacer(),
                SurfaceIconButton(
                  icon: Icons.settings_outlined,
                  tooltip: 'Réglages',
                  onPressed: () => context.go('/reglages'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: BrandColors.gradient,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.background,
                      ),
                      child: AvatarView(
                        avatar: user.avatar,
                        fallbackText: user.pseudo,
                        size: 92,
                        radius: 46,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user.pseudo,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.anton(
                      fontSize: 30,
                      height: 1.05,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.memberSinceLabel,
                    style: GoogleFonts.oswald(
                      fontSize: 12,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    child: Text(
                      user.bio.trim().isEmpty
                          ? 'Ajoutez une bio pour présenter vos goûts cinéma.'
                          : user.bio,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.oswald(
                        fontSize: 13,
                        height: 1.45,
                        color: user.bio.trim().isEmpty
                            ? palette.outline
                            : palette.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 190,
                    child: SecondaryActionButton(
                      label: 'Modifier le profil',
                      icon: Icons.edit_outlined,
                      height: 42,
                      onPressed: () => context.push('/profil/modifier'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: palette.surfaceLowest,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.outlineVariant),
              ),
              child: Row(
                children: [
                  _ProfileStat(
                    value: '${dashboard?.seenCount ?? 0}',
                    label: 'Vus',
                  ),
                  _divider(palette),
                  _ProfileStat(
                    value: '${dashboard?.toSeeCount ?? 0}',
                    label: 'À voir',
                  ),
                  _divider(palette),
                  _ProfileStat(
                    value: dashboard?.averageNote == null
                        ? '—'
                        : formatNote(dashboard!.averageNote),
                    label: 'Note moy.',
                  ),
                  _divider(palette),
                  _ProfileStat(
                    value: '${dashboard?.totalCount ?? 0}',
                    label: 'Titres',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MiniInfoCard(
                    icon: Icons.local_fire_department_outlined,
                    label: 'Genre favori',
                    value: favoriteGenre ?? 'À découvrir',
                    accent: palette.secondary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniInfoCard(
                    icon: Icons.schedule_rounded,
                    label: 'Temps visionné',
                    value: dashboard == null
                        ? '—'
                        : formatTotalDuration(dashboard.watchedMinutes),
                    accent: palette.primary,
                  ),
                ),
              ],
            ),
            SectionHeader(
              title: 'Mes amis',
              trailing: 'Ajouter',
              onTrailingTap: () => showAddFriendSheet(context, ref),
            ),
            friendsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => Text(
                'Impossible de charger vos amis.',
                style: GoogleFonts.oswald(color: palette.error),
              ),
              data: (friends) {
                if (friends.isEmpty) {
                  return _InlineEmpty(
                    icon: Icons.people_outline_rounded,
                    text:
                        'Aucun ami pour l’instant. Ajoutez un autre profil local '
                        'pour partager vos listes.',
                    actionLabel: 'Ajouter un ami',
                    onAction: () => showAddFriendSheet(context, ref),
                  );
                }
                return SizedBox(
                  height: 92,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: friends.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final friend = friends[index];
                      return _FriendBubble(friend: friend);
                    },
                  ),
                );
              },
            ),
            SectionHeader(
              title: 'Listes partagées',
              trailing: 'Créer',
              onTrailingTap: () => _createList(context, ref),
            ),
            listsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => Text(
                'Impossible de charger vos listes.',
                style: GoogleFonts.oswald(color: palette.error),
              ),
              data: (lists) {
                if (lists.isEmpty) {
                  return _InlineEmpty(
                    icon: Icons.folder_shared_outlined,
                    text:
                        'Créez des sélections de titres à partager avec vos amis. '
                        'Ils pourront les consulter et les importer.',
                    actionLabel: 'Créer une liste',
                    onAction: () => _createList(context, ref),
                  );
                }
                return Column(
                  children: [
                    for (final list in lists.take(3))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _SharedListTile(list: list),
                      ),
                    if (lists.length > 3)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () => context.push('/listes'),
                          child: Text(
                            'Voir mes ${lists.length} listes',
                            style: GoogleFonts.oswald(fontSize: 12.5),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            _PrivacyNote(isPublic: user.isPublic),
          ],
        ),
      ),
    );
  }

  Widget _divider(AppPalette palette) {
    return Container(
      width: 1,
      height: 38,
      color: palette.outlineVariant,
    );
  }

  Future<void> _createList(BuildContext context, WidgetRef ref) async {
    final list = await showCreateSharedListDialog(context, ref);
    if (list == null || !context.mounted) return;
    ref.invalidate(mySharedListsProvider);
    AppSnackBar.show(context, 'Liste « ${list.nom} » créée.');
    if (list.id != null) {
      context.push('/liste/${list.id}');
    }
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.anton(
                fontSize: 20,
                height: 1,
                color: palette.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.oswald(
                fontSize: 10,
                color: palette.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniInfoCard extends StatelessWidget {
  const _MiniInfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: accent),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.oswald(
                    fontSize: 10,
                    color: palette.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.oswald(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: palette.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FriendBubble extends StatelessWidget {
  const _FriendBubble({required this.friend});

  final UserProfile friend;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return GestureDetector(
      onTap: () => context.push('/ami/${friend.id}'),
      child: SizedBox(
        width: 66,
        child: Column(
          children: [
            AvatarView(
              avatar: friend.avatar,
              fallbackText: friend.pseudo,
              size: 58,
              radius: 29,
            ),
            const SizedBox(height: 6),
            Text(
              friend.pseudo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.oswald(
                fontSize: 11,
                color: palette.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SharedListTile extends StatelessWidget {
  const _SharedListTile({required this.list});

  final SharedList list;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: palette.surfaceLowest,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          if (list.id != null) context.push('/liste/${list.id}');
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: palette.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: palette.secondaryContainer,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.playlist_play_rounded,
                  size: 20,
                  color: palette.secondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      list.nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.oswald(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: palette.onSurface,
                      ),
                    ),
                    Text(
                      '${formatCount(list.itemCount, 'titre')} · '
                      '${list.isPublic ? 'Partagée' : 'Privée'}',
                      style: GoogleFonts.oswald(
                        fontSize: 10.5,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 19,
                color: palette.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({
    required this.icon,
    required this.text,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22, color: palette.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.oswald(
              fontSize: 12,
              height: 1.45,
              color: palette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote({required this.isPublic});

  final bool isPublic;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          isPublic ? Icons.public_rounded : Icons.lock_outline_rounded,
          size: 12,
          color: palette.outline,
        ),
        const SizedBox(width: 5),
        Text(
          isPublic
              ? 'Collection visible par vos amis'
              : 'Collection privée',
          style: GoogleFonts.oswald(
            fontSize: 10.5,
            color: palette.outline,
          ),
        ),
      ],
    );
  }
}

Future<void> showAddFriendSheet(BuildContext context, WidgetRef ref) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return Consumer(
        builder: (context, sheetRef, _) {
          final palette = AppPalette.of(context);
          final suggestionsAsync = sheetRef.watch(friendSuggestionsProvider);
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                20 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ajouter un ami',
                    style: GoogleFonts.anton(
                      fontSize: 24,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ShowFlix est 100 % local : vos amis sont les autres profils '
                    'créés sur cet appareil.',
                    style: GoogleFonts.oswald(
                      fontSize: 12.5,
                      height: 1.45,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Flexible(
                    child: suggestionsAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 26),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (_, __) => Text(
                        'Impossible de charger les profils.',
                        style: GoogleFonts.oswald(color: palette.error),
                      ),
                      data: (suggestions) {
                        if (suggestions.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 22),
                            child: Text(
                              'Tous les profils de cet appareil sont déjà vos amis. '
                              'Créez un nouveau profil depuis l’écran de connexion '
                              'pour tester le partage.',
                              style: GoogleFonts.oswald(
                                fontSize: 13,
                                height: 1.45,
                                color: palette.onSurfaceVariant,
                              ),
                            ),
                          );
                        }
                        return ListView.separated(
                          shrinkWrap: true,
                          itemCount: suggestions.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final profile = suggestions[index];
                            return Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: palette.surfaceLow,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  AvatarView(
                                    avatar: profile.avatar,
                                    fallbackText: profile.pseudo,
                                    size: 42,
                                    radius: 21,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          profile.pseudo,
                                          style: GoogleFonts.oswald(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                            color: palette.onSurface,
                                          ),
                                        ),
                                        Text(
                                          profile.bio.trim().isEmpty
                                              ? profile.memberSinceLabel
                                              : profile.bio,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.oswald(
                                            fontSize: 10.5,
                                            color:
                                                palette.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  FilledButton(
                                    onPressed: () async {
                                      final me = sheetRef.read(authProvider);
                                      if (me?.id == null ||
                                          profile.id == null) {
                                        return;
                                      }
                                      await sheetRef
                                          .read(friendRepositoryProvider)
                                          .addFriend(me!.id!, profile.id!);
                                      sheetRef.invalidate(friendsProvider);
                                      sheetRef.invalidate(
                                        friendSuggestionsProvider,
                                      );
                                      sheetRef.invalidate(
                                        friendProfileProvider,
                                      );
                                      sheetRef.invalidate(
                                        friendsCountProvider,
                                      );
                                      if (sheetContext.mounted) {
                                        AppSnackBar.show(
                                          sheetContext,
                                          '${profile.pseudo} ajouté à vos amis.',
                                        );
                                      }
                                    },
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size(0, 36),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                    ),
                                    child: const Text('Ajouter'),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
```

## `lib/screens/settings/settings_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/api_config.dart';
import '../../core/app_palette.dart';
import '../../data/repositories/auth_repository.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/section_header.dart';
import '../../widgets/showflix_logo.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final settings = ref.watch(settingsProvider);
    final user = ref.watch(authProvider);
    final tmdb = ref.read(tmdbServiceProvider);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          children: [
            Row(
              children: [
                const ShowFlixLogo(fontSize: 25),
                const Spacer(),
                Text(
                  'RÉGLAGES',
                  style: GoogleFonts.oswald(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Réglages',
              style: GoogleFonts.anton(
                fontSize: 32,
                height: 1.03,
                color: palette.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Personnalisez l’apparence et le comportement de ShowFlix.',
              style: GoogleFonts.oswald(
                fontSize: 13,
                height: 1.45,
                color: palette.onSurfaceVariant,
              ),
            ),
            SectionHeader(title: 'Apparence'),
            Row(
              children: [
                Expanded(
                  child: _ThemeChoice(
                    label: 'Sombre',
                    icon: Icons.dark_mode_outlined,
                    selected: settings.isDark,
                    onTap: () =>
                        ref.read(settingsProvider.notifier).setDarkMode(true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ThemeChoice(
                    label: 'Clair',
                    icon: Icons.light_mode_outlined,
                    selected: !settings.isDark,
                    onTap: () =>
                        ref.read(settingsProvider.notifier).setDarkMode(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SettingsCard(
              children: [
                _SwitchTile(
                  icon: Icons.local_movies_outlined,
                  title: 'Lecture automatique des bandes-annonces',
                  subtitle:
                      'Prépare la lecture des aperçus dans les fiches titres.',
                  value: settings.autoplayTrailers,
                  onChanged: (value) =>
                      ref.read(settingsProvider.notifier).setAutoplay(value),
                ),
                Divider(color: palette.outlineVariant, height: 1),
                _SwitchTile(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifications',
                  subtitle:
                      'Rappels de vos titres en attente et nouveautés de vos amis.',
                  value: settings.notificationsEnabled,
                  onChanged: (value) =>
                      ref.read(settingsProvider.notifier).setNotifications(value),
                ),
              ],
            ),
            SectionHeader(title: 'Confidentialité'),
            _SettingsCard(
              children: [
                _SwitchTile(
                  icon: settings.isPublic
                      ? Icons.public_rounded
                      : Icons.lock_outline_rounded,
                  title: 'Collection visible par mes amis',
                  subtitle: settings.isPublic
                      ? 'Les autres profils locaux peuvent voir vos titres et vos notes.'
                      : 'Seules vos listes marquées comme partagées restent visibles.',
                  value: settings.isPublic,
                  onChanged: (value) =>
                      ref.read(settingsProvider.notifier).setPublic(value),
                ),
              ],
            ),
            SectionHeader(title: 'Recherche TMDB'),
            _SettingsCard(
              children: [
                _SettingsTile(
                  icon: Icons.auto_awesome_outlined,
                  title: 'Clé API TMDB',
                  subtitle: tmdb.hasCredentials
                      ? (tmdb.isUsingManualKey
                          ? 'Clé personnelle enregistrée sur cet appareil.'
                          : 'Clé fournie au lancement de l’application.')
                      : 'Ajoutez une clé pour pré-remplir vos fiches automatiquement.',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: tmdb.hasCredentials
                          ? palette.successContainer
                          : palette.errorContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      tmdb.hasCredentials ? 'Active' : 'Inactive',
                      style: GoogleFonts.oswald(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: tmdb.hasCredentials
                            ? palette.success
                            : palette.error,
                      ),
                    ),
                  ),
                  onTap: () => _showTmdbKeyDialog(context, ref),
                ),
              ],
            ),
            SectionHeader(title: 'Compte'),
            _SettingsCard(
              children: [
                InkWell(
                  onTap: () => context.push('/profil/modifier'),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        AvatarView(
                          avatar: user?.avatar,
                          fallbackText: user?.pseudo ?? '?',
                          size: 44,
                          radius: 22,
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.pseudo ?? 'Profil',
                                style: GoogleFonts.oswald(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: palette.onSurface,
                                ),
                              ),
                              Text(
                                user?.memberSinceLabel ?? '',
                                style: GoogleFonts.oswald(
                                  fontSize: 10.5,
                                  color: palette.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: palette.outline,
                        ),
                      ],
                    ),
                  ),
                ),
                Divider(color: palette.outlineVariant, height: 1),
                _SettingsTile(
                  icon: Icons.insights_outlined,
                  title: 'Statistiques du compte',
                  subtitle: 'Ancienneté, collection, temps de visionnage.',
                  onTap: () => context.push('/profil/statistiques'),
                ),
                Divider(color: palette.outlineVariant, height: 1),
                _SettingsTile(
                  icon: Icons.folder_shared_outlined,
                  title: 'Mes listes partagées',
                  subtitle: 'Créer, consulter et importer des sélections.',
                  onTap: () => context.push('/listes'),
                ),
              ],
            ),
            SectionHeader(title: 'À propos'),
            _SettingsCard(
              children: [
                _SettingsTile(
                  icon: Icons.movie_creation_outlined,
                  title: 'ShowFlix',
                  subtitle:
                      'Votre cinémathèque personnelle, 100 % locale. Version 1.0.0.',
                ),
                Divider(color: palette.outlineVariant, height: 1),
                _SettingsTile(
                  icon: Icons.phonelink_lock_outlined,
                  title: 'Données locales',
                  subtitle:
                      'Profils, titres, notes et listes sont stockés dans une base '
                      'SQLite privée. Vider les données de l’app efface tout.',
                ),
              ],
            ),
            const SizedBox(height: 22),
            SecondaryActionButton(
              label: 'Se déconnecter',
              icon: Icons.logout_rounded,
              onPressed: () => _logout(context, ref),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () => _deleteAccount(context, ref),
                icon: Icon(
                  Icons.delete_forever_outlined,
                  size: 18,
                  color: palette.error,
                ),
                label: Text(
                  'Supprimer mon compte',
                  style: TextStyle(color: palette.error),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                'Toutes vos données restent sur cet appareil.',
                style: GoogleFonts.oswald(
                  fontSize: 10.5,
                  color: palette.outline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Se déconnecter ?',
      message:
          'Votre collection reste enregistrée localement. Vous pourrez vous '
          'reconnecter avec votre pseudonyme et votre mot de passe.',
      confirmLabel: 'Déconnexion',
    );
    if (!confirmed || !context.mounted) return;
    await ref.read(authProvider.notifier).logout();
    if (!context.mounted) return;
    context.go('/login');
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DeleteAccountDialog(),
    );
    if (deleted == true && context.mounted) {
      context.go('/login');
    }
  }

  Future<void> _showTmdbKeyDialog(BuildContext context, WidgetRef ref) async {
    await showDialog<void>(
      context: context,
      builder: (_) => const _TmdbKeyDialog(),
    );
    if (!context.mounted) return;
    AppSnackBar.show(context, 'Réglage TMDB mis à jour.');
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? palette.secondaryContainer : palette.surfaceLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? palette.secondary : palette.outlineVariant,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 22,
                color: selected ? palette.secondary : palette.onSurfaceVariant,
              ),
              const SizedBox(height: 7),
              Text(
                label,
                style: GoogleFonts.oswald(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected
                      ? palette.onSecondaryContainer
                      : palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Column(children: children),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      child: Row(
        children: [
          Icon(icon, size: 19, color: palette.onSurfaceVariant),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.oswald(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: palette.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.oswald(
                    fontSize: 10.5,
                    height: 1.35,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 19, color: palette.onSurfaceVariant),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.oswald(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.oswald(
                      fontSize: 10.5,
                      height: 1.35,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ??
                (onTap == null
                    ? const SizedBox.shrink()
                    : Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: palette.outline,
                      )),
          ],
        ),
      ),
    );
  }
}

class _TmdbKeyDialog extends ConsumerStatefulWidget {
  const _TmdbKeyDialog();

  @override
  ConsumerState<_TmdbKeyDialog> createState() => _TmdbKeyDialogState();
}

class _TmdbKeyDialogState extends ConsumerState<_TmdbKeyDialog> {
  final _controller = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final saved = ref
        .read(sharedPreferencesProvider)
        .getString(ApiConfig.tmdbKeyPreference);
    _controller.text = saved ?? '';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await ref.read(tmdbServiceProvider).saveManualKey(_controller.text);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final hasBuildKey = ApiConfig.tmdbApiKey.isNotEmpty ||
        ApiConfig.tmdbReadToken.isNotEmpty;
    return AlertDialog(
      title: const Text('Clé API TMDB'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'La recherche TMDB permet de pré-remplir automatiquement le nom, '
              'l’année, les genres, le casting, le synopsis et l’affiche.',
              style: GoogleFonts.oswald(
                fontSize: 13,
                height: 1.45,
                color: palette.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Créez une clé API gratuite sur themoviedb.org, puis collez-la '
              'ci-dessous. Elle est stockée uniquement sur votre téléphone.',
              style: GoogleFonts.oswald(
                fontSize: 11.5,
                height: 1.45,
                color: palette.outline,
              ),
            ),
            if (hasBuildKey) ...[
              const SizedBox(height: 8),
              Text(
                'Une clé de lancement est déjà configurée. Laisser vide pour '
                'l’utiliser.',
                style: GoogleFonts.oswald(
                  fontSize: 11,
                  color: palette.success,
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              autofocus: true,
              style: GoogleFonts.oswald(fontSize: 14),
              decoration: const InputDecoration(
                hintText: 'Clé API v3',
                prefixIcon: Icon(Icons.vpn_key_outlined, size: 19),
              ),
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Fermer'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Enregistrer'),
        ),
      ],
    );
  }
}

class _DeleteAccountDialog extends ConsumerStatefulWidget {
  const _DeleteAccountDialog();

  @override
  ConsumerState<_DeleteAccountDialog> createState() =>
      _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<_DeleteAccountDialog> {
  final _controller = TextEditingController();
  bool _deleting = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final password = _controller.text;
    if (password.isEmpty) {
      setState(() => _error = 'Saisissez votre mot de passe.');
      return;
    }
    setState(() {
      _deleting = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).deleteAccount(password);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _error = 'Suppression impossible. Réessayez.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return AlertDialog(
      title: const Text('Supprimer mon compte ?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tous vos titres, notes, listes et amitiés seront définitivement '
            'effacés de cet appareil. Cette action est irréversible.',
            style: GoogleFonts.oswald(
              fontSize: 13,
              height: 1.45,
              color: palette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            obscureText: true,
            autofocus: true,
            style: GoogleFonts.oswald(fontSize: 14),
            onSubmitted: (_) => _delete(),
            decoration: const InputDecoration(
              hintText: 'Mot de passe du profil',
              prefixIcon: Icon(Icons.lock_outline_rounded, size: 19),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: GoogleFonts.oswald(
                fontSize: 12,
                color: palette.error,
              ),
            ),
          ],
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      actions: [
        TextButton(
          onPressed: _deleting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _deleting ? null : _delete,
          style: FilledButton.styleFrom(backgroundColor: palette.error),
          child: _deleting
              ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Supprimer'),
        ),
      ],
    );
  }
}
```

## `lib/screens/shell/main_shell.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    var selected = 0;
    if (location.startsWith('/stats')) {
      selected = 1;
    } else if (location.startsWith('/reglages')) {
      selected = 3;
    } else if (location.startsWith('/profil')) {
      selected = 4;
    }

    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: _ShowFlixBottomBar(
        selectedIndex: selected,
        onSelect: (index) {
          switch (index) {
            case 0:
              context.go('/accueil');
            case 1:
              context.go('/stats');
            case 3:
              context.go('/reglages');
            case 4:
              context.go('/profil');
          }
        },
        onAdd: () => context.push('/titre/ajouter'),
      ),
    );
  }
}

class _ShowFlixBottomBar extends StatelessWidget {
  const _ShowFlixBottomBar({
    required this.selectedIndex,
    required this.onSelect,
    required this.onAdd,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(
          top: BorderSide(color: palette.outlineVariant.withValues(alpha: 0.7)),
        ),
        boxShadow: [
          BoxShadow(
            color: palette.shadow,
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Row(
                children: [
                  _NavItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: 'Accueil',
                    active: selectedIndex == 0,
                    onTap: () => onSelect(0),
                  ),
                  _NavItem(
                    icon: Icons.insights_outlined,
                    activeIcon: Icons.insights_rounded,
                    label: 'Stats',
                    active: selectedIndex == 1,
                    onTap: () => onSelect(1),
                  ),
                  const Expanded(child: SizedBox()),
                  _NavItem(
                    icon: Icons.settings_outlined,
                    activeIcon: Icons.settings_rounded,
                    label: 'Réglages',
                    active: selectedIndex == 3,
                    onTap: () => onSelect(3),
                  ),
                  _NavItem(
                    icon: Icons.person_outline_rounded,
                    activeIcon: Icons.person_rounded,
                    label: 'Profil',
                    active: selectedIndex == 4,
                    onTap: () => onSelect(4),
                  ),
                ],
              ),
              Positioned(
                top: -17,
                child: Semantics(
                  button: true,
                  label: 'Ajouter un titre',
                  child: GestureDetector(
                    onTap: onAdd,
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        gradient: BrandColors.gradient,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: palette.surface,
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: BrandColors.purple.withValues(alpha: 0.38),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final color = active ? palette.primary : palette.onSurfaceVariant;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(active ? activeIcon : icon, size: 21, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.oswald(
                fontSize: 9.5,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

## `lib/screens/titles/titles_list_screen.dart`

```dart
import 'dart:math';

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
import '../../widgets/genre_selector.dart';
import '../../widgets/poster_image.dart';
import '../../widgets/shared_list_dialogs.dart';
import '../../widgets/showflix_logo.dart';
import '../../widgets/titre_card.dart';

class TitlesListScreen extends ConsumerStatefulWidget {
  const TitlesListScreen({super.key});

  @override
  ConsumerState<TitlesListScreen> createState() => _TitlesListScreenState();
}

class _TitlesListScreenState extends ConsumerState<TitlesListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final titlesAsync = ref.watch(titresProvider);
    final query = ref.watch(titreQueryProvider);
    final visibleAsync = ref.watch(visibleTitresProvider);
    final allTitles = titlesAsync.value ?? const <Titre>[];
    final seenCount = ref.watch(seenCountProvider);
    final toSeeCount = ref.watch(toSeeCountProvider);
    final remaining = allTitles
        .where((titre) => !titre.vu)
        .fold<int>(0, (sum, titre) => sum + titre.duree);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => ref.read(titresProvider.notifier).refresh(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 18, 8),
                  child: Row(
                    children: [
                      const ShowFlixLogo(fontSize: 25),
                      const Spacer(),
                      Text(
                        '${allTitles.length} titre${allTitles.length > 1 ? 's' : ''}',
                        style: GoogleFonts.oswald(
                          fontSize: 12.5,
                          color: palette.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 10),
                      SurfaceIconButton(
                        icon: Icons.share_outlined,
                        tooltip: 'Partager ma liste',
                        onPressed: () => showShareListsSheet(context, ref),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _StatusTabs(
                  seen: query.seen,
                  toSeeCount: toSeeCount,
                  seenCount: seenCount,
                  onChanged: (seen) {
                    ref.read(titreQueryProvider.notifier).setSeen(seen);
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    children: [
                      _RouletteBanner(
                        remaining: remaining,
                        onTap: () => _pickRandom(allTitles),
                      ),
                      const SizedBox(height: 12),
                      _SearchRow(
                        controller: _searchController,
                        query: query,
                        onSearch: (value) => ref
                            .read(titreQueryProvider.notifier)
                            .setSearch(value),
                        onSort: () => _openSortSheet(query.sort),
                        onFilter: () => _openFilterSheet(),
                      ),
                      if (query.genres.isNotEmpty || query.search.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: _ActiveFilters(
                            query: query,
                            onClearSearch: () {
                              _searchController.clear();
                              ref
                                  .read(titreQueryProvider.notifier)
                                  .setSearch('');
                            },
                            onRemoveGenre: (genre) => ref
                                .read(titreQueryProvider.notifier)
                                .toggleGenre(genre),
                            onClearGenres: () => ref
                                .read(titreQueryProvider.notifier)
                                .clearGenres(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              ..._buildContent(
                titlesAsync: titlesAsync,
                visibleAsync: visibleAsync,
                allTitles: allTitles,
                query: query,
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 108)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent({
    required AsyncValue<List<Titre>> titlesAsync,
    required AsyncValue<List<Titre>> visibleAsync,
    required List<Titre> allTitles,
    required TitreQuery query,
  }) {
    if (titlesAsync.isLoading && allTitles.isEmpty) {
      return [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.58,
            ),
            delegate: SliverChildBuilderDelegate(
              (_, __) => const _SkeletonCard(),
              childCount: 4,
            ),
          ),
        ),
      ];
    }

    if (titlesAsync.hasError && allTitles.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: Icons.storage_outlined,
            title: 'Base locale indisponible',
            message: 'Impossible de lire votre collection pour le moment.',
            actionLabel: 'Réessayer',
            actionIcon: Icons.refresh_rounded,
            onAction: () => ref.invalidate(titresProvider),
          ),
        ),
      ];
    }

    final visible = visibleAsync.value ?? const <Titre>[];
    if (visible.isEmpty) {
      if (allTitles.isEmpty) {
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.movie_creation_outlined,
              title: 'Votre collection commence ici',
              message:
                  'Ajoutez votre premier film ou votre première série pour '
                  'garder une trace de ce que vous voulez voir.',
              actionLabel: 'Ajouter un titre',
              onAction: () => context.push('/titre/ajouter'),
            ),
          ),
        ];
      }

      if (query.search.trim().isNotEmpty) {
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Aucun résultat',
              message:
                  'Aucun titre ne correspond à « ${query.search.trim()} ».',
              actionLabel: 'Effacer la recherche',
              actionIcon: Icons.close_rounded,
              onAction: () {
                _searchController.clear();
                ref.read(titreQueryProvider.notifier).setSearch('');
              },
            ),
          ),
        ];
      }

      if (query.genres.isNotEmpty) {
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.tune_rounded,
              title: 'Aucun titre pour ces genres',
              message:
                  'Essayez d’élargir votre sélection ou de retirer un filtre.',
              actionLabel: 'Réinitialiser les filtres',
              actionIcon: Icons.restart_alt_rounded,
              onAction: () =>
                  ref.read(titreQueryProvider.notifier).clearGenres(),
            ),
          ),
        ];
      }

      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: query.seen
                ? Icons.done_all_rounded
                : Icons.bookmark_border_rounded,
            title: query.seen ? 'Aucun titre déjà vu' : 'Aucun titre à voir',
            message: query.seen
                ? 'Marquez un titre comme vu depuis sa fiche pour le retrouver ici.'
                : 'Ajoutez un film ou une série à votre liste « À voir ».',
            actionLabel: 'Ajouter un titre',
            onAction: () => context.push('/titre/ajouter'),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 14,
            childAspectRatio: 0.58,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final titre = visible[index];
              return TitreCard(
                titre: titre,
                hero: titre.id != null,
                onTap: () {
                  if (titre.id != null) {
                    context.push('/titre/${titre.id}');
                  }
                },
                onLongPress: () => _openQuickActions(titre),
              );
            },
            childCount: visible.length,
          ),
        ),
      ),
    ];
  }

  Future<void> _openSortSheet(TitreSort current) async {
    final result = await showModalBottomSheet<TitreSort>(
      context: context,
      builder: (sheetContext) {
        final palette = AppPalette.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trier la liste',
                  style: GoogleFonts.anton(
                    fontSize: 24,
                    color: palette.onSurface,
                  ),
                ),
                const SizedBox(height: 10),
                for (final sort in TitreSort.values)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    leading: Icon(
                      sort == current
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: sort == current
                          ? palette.secondary
                          : palette.outline,
                      size: 20,
                    ),
                    title: Text(
                      sort.label,
                      style: GoogleFonts.oswald(
                        fontSize: 15,
                        color: palette.onSurface,
                      ),
                    ),
                    onTap: () => Navigator.of(sheetContext).pop(sort),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (result != null) {
      ref.read(titreQueryProvider.notifier).setSort(result);
    }
  }

  Future<void> _openFilterSheet() async {
    final titles = ref.read(titresProvider).value ?? const <Titre>[];
    final genres = ref.read(allGenresProvider);
    final counts = <String, int>{};
    for (final titre in titles) {
      for (final genre in titre.genres) {
        counts[genre] = (counts[genre] ?? 0) + 1;
      }
    }
    final result = await showGenreFilterSheet(
      context,
      genres: genres,
      counts: counts,
      selected: ref.read(titreQueryProvider).genres,
    );
    if (result != null) {
      ref.read(titreQueryProvider.notifier).setGenres(result);
    }
  }

  Future<void> _pickRandom(List<Titre> titles) async {
    final pool = titles.where((titre) => !titre.vu).toList();
    if (pool.isEmpty) {
      AppSnackBar.show(
        context,
        'Ajoutez d’abord un titre dans « À voir » pour lancer la roulette.',
        error: true,
      );
      return;
    }
    final titre = pool[Random().nextInt(pool.length)];
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final palette = AppPalette.of(dialogContext);
        return Dialog(
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: PosterImage(path: titre.imagePath, title: titre.nom),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                child: Column(
                  children: [
                    Text(
                      'Ce soir, on regarde…',
                      style: GoogleFonts.oswald(
                        fontSize: 12,
                        letterSpacing: 0.4,
                        color: palette.secondary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      titre.nom,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.anton(
                        fontSize: 25,
                        height: 1.1,
                        color: palette.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      titre.subtitle,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.oswald(
                        fontSize: 13,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: PrimaryActionButton(
                        label: 'Voir la fiche',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                          if (titre.id != null) {
                            context.push('/titre/${titre.id}');
                          }
                        },
                        height: 46,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('Pas ce soir'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openQuickActions(Titre titre) async {
    final palette = AppPalette.of(context);
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          titre.nom,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.anton(
                            fontSize: 21,
                            color: palette.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ListTile(
                  leading: Icon(
                    Icons.visibility_outlined,
                    color: palette.onSurfaceVariant,
                  ),
                  title: const Text('Voir la fiche'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    if (titre.id != null) {
                      context.push('/titre/${titre.id}');
                    }
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.edit_outlined,
                    color: palette.onSurfaceVariant,
                  ),
                  title: const Text('Modifier le titre'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    if (titre.id != null) {
                      context.push('/titre/${titre.id}/modifier');
                    }
                  },
                ),
                ListTile(
                  leading: Icon(
                    titre.vu
                        ? Icons.bookmark_border_rounded
                        : Icons.check_circle_outline_rounded,
                    color: palette.onSurfaceVariant,
                  ),
                  title: Text(
                    titre.vu ? 'Repasser en « À voir »' : 'Marquer comme vu',
                  ),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await ref.read(titresProvider.notifier).toggleSeen(titre);
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.playlist_add_rounded,
                    color: palette.onSurfaceVariant,
                  ),
                  title: const Text('Ajouter à une liste partagée'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    showAddToSharedListSheet(context, ref, titre);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.delete_outline_rounded, color: palette.error),
                  title: Text(
                    'Supprimer',
                    style: TextStyle(color: palette.error),
                  ),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await _delete(titre);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _delete(Titre titre) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Supprimer ce titre ?',
      message:
          '« ${titre.nom} » sera retiré de votre collection. Cette action est définitive.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(titresProvider.notifier).delete(titre);
    if (!mounted) return;
    AppSnackBar.show(context, 'Titre supprimé.');
  }
}

class _StatusTabs extends StatelessWidget {
  const _StatusTabs({
    required this.seen,
    required this.toSeeCount,
    required this.seenCount,
    required this.onChanged,
  });

  final bool seen;
  final int toSeeCount;
  final int seenCount;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: palette.outlineVariant),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _TabButton(
            label: 'À voir',
            count: toSeeCount,
            icon: Icons.bookmark_border_rounded,
            active: !seen,
            onTap: () => onChanged(false),
          ),
          const SizedBox(width: 22),
          _TabButton(
            label: 'Déjà vus',
            count: seenCount,
            icon: Icons.done_all_rounded,
            active: seen,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.count,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final int count;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final color = active ? palette.onSurface : palette.onSurfaceVariant;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: active ? palette.onSurface : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: color),
              const SizedBox(width: 7),
              Text(
                label,
                style: GoogleFonts.oswald(
                  fontSize: 14.5,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  color: color,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: active ? palette.secondaryContainer : palette.surfaceLow,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: GoogleFonts.oswald(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: active ? palette.onSecondaryContainer : palette.outline,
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

class _RouletteBanner extends StatelessWidget {
  const _RouletteBanner({required this.remaining, required this.onTap});

  final int remaining;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: palette.surfaceLow,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: palette.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: palette.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.casino_outlined,
                  size: 18,
                  color: palette.secondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Qu’est-ce qu’on regarde ce soir ?',
                  style: GoogleFonts.oswald(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: palette.onSurface,
                  ),
                ),
              ),
              Text(
                '${formatTotalDuration(remaining)} à voir',
                style: GoogleFonts.oswald(
                  fontSize: 10.5,
                  color: palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({
    required this.controller,
    required this.query,
    required this.onSearch,
    required this.onSort,
    required this.onFilter,
  });

  final TextEditingController controller;
  final TitreQuery query;
  final ValueChanged<String> onSearch;
  final VoidCallback onSort;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 44,
            child: TextField(
              controller: controller,
              onChanged: onSearch,
              textInputAction: TextInputAction.search,
              style: GoogleFonts.oswald(
                fontSize: 13.5,
                color: palette.onSurface,
              ),
              decoration: InputDecoration(
                hintText: 'Rechercher…',
                hintStyle: GoogleFonts.oswald(
                  fontSize: 13.5,
                  color: palette.outline,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 19,
                  color: palette.onSurfaceVariant,
                ),
                contentPadding: EdgeInsets.zero,
                fillColor: palette.surfaceLow,
                suffixIcon: query.search.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 17),
                        onPressed: () {
                          controller.clear();
                          onSearch('');
                        },
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _SmallSquareButton(
          icon: Icons.swap_vert_rounded,
          tooltip: 'Trier',
          onTap: onSort,
        ),
        const SizedBox(width: 8),
        _SmallSquareButton(
          icon: Icons.tune_rounded,
          tooltip: 'Filtrer par genre',
          onTap: onFilter,
          badge: query.activeFilterCount,
        ),
      ],
    );
  }
}

class _SmallSquareButton extends StatelessWidget {
  const _SmallSquareButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.badge = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: palette.surfaceLow,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: palette.outlineVariant),
          ),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Icon(icon, size: 19, color: palette.onSurfaceVariant),
              if (badge > 0)
                Positioned(
                  right: 5,
                  top: 5,
                  child: Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      color: palette.secondary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$badge',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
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

class _ActiveFilters extends StatelessWidget {
  const _ActiveFilters({
    required this.query,
    required this.onClearSearch,
    required this.onRemoveGenre,
    required this.onClearGenres,
  });

  final TitreQuery query;
  final VoidCallback onClearSearch;
  final ValueChanged<String> onRemoveGenre;
  final VoidCallback onClearGenres;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          if (query.search.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: InputChip(
                label: Text('« ${query.search} »'),
                onDeleted: onClearSearch,
                visualDensity: VisualDensity.compact,
                deleteIcon: const Icon(Icons.close_rounded, size: 14),
              ),
            ),
          for (final genre in query.genres)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: InputChip(
                label: Text(genre),
                onDeleted: () => onRemoveGenre(genre),
                visualDensity: VisualDensity.compact,
                deleteIcon: const Icon(Icons.close_rounded, size: 14),
              ),
            ),
          if (query.genres.isNotEmpty)
            TextButton.icon(
              onPressed: onClearGenres,
              icon: const Icon(Icons.restart_alt_rounded, size: 14),
              label: const Text('Effacer'),
              style: TextButton.styleFrom(
                foregroundColor: palette.onSurfaceVariant,
                textStyle: const TextStyle(fontSize: 11),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
        ],
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineVariant),
      ),
    );
  }
}
```

## `lib/screens/titles/titre_detail_screen.dart`

```dart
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
import '../../widgets/star_rating.dart';

class TitreDetailScreen extends ConsumerWidget {
  const TitreDetailScreen({super.key, required this.titreId});

  final int titreId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titlesAsync = ref.watch(titresProvider);

    return titlesAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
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
          SliverAppBar(
            pinned: true,
            expandedHeight: 430,
            backgroundColor: palette.background,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: SurfaceIconButton(
                icon: Icons.arrow_back_rounded,
                background: palette.surfaceLowest.withValues(alpha: 0.85),
                onPressed: () => context.pop(),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SurfaceIconButton(
                  icon: Icons.edit_outlined,
                  tooltip: 'Modifier',
                  background: palette.surfaceLowest.withValues(alpha: 0.85),
                  onPressed: () {
                    if (titre.id != null) {
                      context.push('/titre/${titre.id}/modifier');
                    }
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: SurfaceIconButton(
                  icon: Icons.ios_share_rounded,
                  tooltip: 'Partager',
                  background: palette.surfaceLowest.withValues(alpha: 0.85),
                  onPressed: () => showAddToSharedListSheet(
                    context,
                    ref,
                    titre,
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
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
                          palette.background.withValues(alpha: 0.25),
                          palette.background.withValues(alpha: 0.0),
                          palette.background.withValues(alpha: 0.7),
                          palette.background,
                        ],
                        stops: const [0, 0.35, 0.82, 1],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Badge(
                        label: titre.typeLabel,
                        color: palette.secondary,
                        background: palette.secondaryContainer,
                      ),
                      _Badge(
                        label: titre.vu ? 'Déjà vu' : 'À voir',
                        color: titre.vu
                            ? palette.success
                            : palette.onSurfaceVariant,
                        background: titre.vu
                            ? palette.successContainer
                            : palette.surfaceLow,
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
                      fontSize: 36,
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
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      if (titre.vu && titre.note != null) ...[
                        RatingPill(note: titre.note!),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: PrimaryActionButton(
                            label: titre.vu
                                ? 'Repasser en « À voir »'
                                : 'Marquer comme vu',
                            icon: titre.vu
                                ? Icons.bookmark_border_rounded
                                : Icons.check_circle_outline_rounded,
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
                      ),
                    ],
                  ),
                  if (!titre.vu) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Astuce : marquez le titre comme vu pour débloquer la note '
                      'et la date de visionnage.',
                      style: GoogleFonts.oswald(
                        fontSize: 11.5,
                        height: 1.4,
                        color: palette.outline,
                      ),
                    ),
                  ],
                  SectionHeader(title: 'Synopsis'),
                  SectionCard(
                    child: Text(
                      titre.synopsis.trim().isEmpty
                          ? 'Aucun synopsis renseigné pour ce titre.'
                          : titre.synopsis,
                      style: GoogleFonts.oswald(
                        fontSize: 14.5,
                        height: 1.55,
                        color: titre.synopsis.trim().isEmpty
                            ? palette.outline
                            : palette.onSurfaceVariant,
                      ),
                    ),
                  ),
                  SectionHeader(title: 'Informations'),
                  SectionCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 2,
                    ),
                    child: Column(
                      children: [
                        InfoRow(
                          icon: Icons.calendar_today_outlined,
                          label: 'Année de sortie',
                          value: titre.annee == 0 ? '—' : '${titre.annee}',
                        ),
                        InfoRow(
                          icon: Icons.timer_outlined,
                          label: titre.isSerie ? 'Durée par épisode' : 'Durée',
                          value: titre.durationLabel,
                        ),
                        InfoRow(
                          icon: Icons.live_tv_outlined,
                          label: 'Plateforme',
                          value: titre.plateforme,
                        ),
                        if (titre.isSerie)
                          InfoRow(
                            icon: Icons.video_library_outlined,
                            label: 'Saison / Épisode',
                            value: titre.saison == null
                                ? '—'
                                : 'Saison ${titre.saison}'
                                    '${titre.episode == null ? '' : ' · Épisode ${titre.episode}'}',
                          ),
                        InfoRow(
                          icon: Icons.theater_comedy_outlined,
                          label: 'Réalisation',
                          value: titre.realisateur.trim().isEmpty
                              ? '—'
                              : titre.realisateur,
                        ),
                        InfoRow(
                          icon: Icons.groups_2_outlined,
                          label: 'Distribution',
                          value: titre.acteurs.trim().isEmpty
                              ? '—'
                              : titre.acteurs,
                        ),
                        InfoRow(
                          icon: Icons.category_outlined,
                          label: 'Genres',
                          value: titre.genres.isEmpty ? '—' : titre.genreLabel,
                          showDivider: false,
                        ),
                      ],
                    ),
                  ),
                  if (titre.vu) ...[
                    SectionHeader(title: 'Mon avis'),
                    SectionCard(
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                titre.ratingLabel,
                                style: GoogleFonts.anton(
                                  fontSize: 58,
                                  height: 0.9,
                                  color: palette.secondary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Text(
                                  '/ 5',
                                  style: GoogleFonts.oswald(
                                    fontSize: 14,
                                    color: palette.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Icon(
                                Icons.star_rounded,
                                color: palette.star,
                                size: 30,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: StarRating(
                              value: titre.note,
                              size: 34,
                              spacing: 6,
                              onChanged: (note) async {
                                await ref
                                    .read(titresProvider.notifier)
                                    .setNote(titre, note);
                                if (!context.mounted) return;
                                AppSnackBar.show(
                                  context,
                                  'Note enregistrée : ${formatNote(note)} / 5',
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Touchez une étoile pour modifier votre note.',
                              style: GoogleFonts.oswald(
                                fontSize: 11.5,
                                color: palette.outline,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Divider(color: palette.outlineVariant),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.event_available_outlined,
                                size: 17,
                                color: palette.onSurfaceVariant,
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  'Visionné le',
                                  style: GoogleFonts.oswald(
                                    fontSize: 13.5,
                                    color: palette.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              Text(
                                formatFrenchDate(titre.dateVisionnage),
                                style: GoogleFonts.oswald(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: palette.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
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
```

## `lib/screens/titles/titre_form_screen.dart`

```dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/formatters.dart';
import '../../core/validators.dart';
import '../../data/models/titre.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/titres_provider.dart';
import '../../services/tmdb_service.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_fields.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/genre_selector.dart';
import '../../widgets/poster_image.dart';
import '../../widgets/section_header.dart';
import '../../widgets/star_rating.dart';

class TitreFormScreen extends ConsumerStatefulWidget {
  const TitreFormScreen({super.key, this.titreId});

  final int? titreId;

  bool get isEditing => titreId != null;

  @override
  ConsumerState<TitreFormScreen> createState() => _TitreFormScreenState();
}

class _TitreFormScreenState extends ConsumerState<TitreFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _anneeController = TextEditingController();
  final _dureeController = TextEditingController();
  final _realisateurController = TextEditingController();
  final _acteursController = TextEditingController();
  final _synopsisController = TextEditingController();
  final _saisonController = TextEditingController();
  final _episodeController = TextEditingController();

  Titre? _existing;
  TitreType _type = TitreType.film;
  Set<String> _genres = <String>{};
  String _plateforme = 'Autre';
  bool _vu = false;
  double? _note;
  DateTime? _dateVisionnage;
  String? _imagePath;
  int? _tmdbId;

  bool _ready = false;
  bool _saving = false;
  bool _downloadingPoster = false;
  bool _genreError = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _anneeController.text = '${DateTime.now().year}';
    _dureeController.text = '90';
    if (widget.isEditing) {
      Future.microtask(_loadExisting);
    } else {
      _ready = true;
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _anneeController.dispose();
    _dureeController.dispose();
    _realisateurController.dispose();
    _acteursController.dispose();
    _synopsisController.dispose();
    _saisonController.dispose();
    _episodeController.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    try {
      final all = await ref.read(titresProvider.future);
      Titre? found;
      for (final titre in all) {
        if (titre.id == widget.titreId) {
          found = titre;
          break;
        }
      }
      if (found == null) {
        setState(() => _loadError = 'Ce titre est introuvable.');
        return;
      }
      _existing = found;
      _nomController.text = found.nom;
      _anneeController.text = found.annee == 0 ? '' : '${found.annee}';
      _dureeController.text = found.duree == 0 ? '' : '${found.duree}';
      _realisateurController.text = found.realisateur;
      _acteursController.text = found.acteurs;
      _synopsisController.text = found.synopsis;
      _saisonController.text = found.saison == null ? '' : '${found.saison}';
      _episodeController.text =
          found.episode == null ? '' : '${found.episode}';
      setState(() {
        _type = found!.type;
        _genres = found.genres.toSet();
        _plateforme =
            kPlatforms.contains(found.plateforme) ? found.plateforme : 'Autre';
        _vu = found.vu;
        _note = found.note;
        _dateVisionnage = found.dateVisionnage;
        _imagePath = found.imagePath;
        _tmdbId = found.tmdbId;
        _ready = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadError = 'Impossible de charger ce titre.');
    }
  }

  Future<void> _pickPoster() async {
    try {
      final path = await ref
          .read(imageStorageProvider)
          .pickImage(folder: 'posters');
      if (path == null || !mounted) return;
      setState(() => _imagePath = path);
    } catch (_) {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        'Impossible d’importer cette image.',
        error: true,
      );
    }
  }

  Future<void> _openTmdbSearch() async {
    final details = await showModalBottomSheet<TmdbTitleDetails>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _TmdbSearchSheet(),
    );
    if (details == null || !mounted) return;
    await _applyTmdbDetails(details);
  }

  Future<void> _applyTmdbDetails(TmdbTitleDetails details) async {
    final result = details.searchResult;
    setState(() {
      _tmdbId = result.id;
      _type = result.type;
      _nomController.text = result.title;
      if (result.year != null) _anneeController.text = '${result.year}';
      _dureeController.text = '${details.duration}';
      _genres = details.genres.toSet();
      _plateforme =
          kPlatforms.contains(details.platform) ? details.platform : 'Autre';
      _realisateurController.text = details.director;
      _acteursController.text = details.actors;
      _synopsisController.text = details.synopsis;
      _saisonController.text =
          details.saison == null ? '' : '${details.saison}';
      _episodeController.text =
          details.episode == null ? '' : '${details.episode}';
      _genreError = false;
      _downloadingPoster = details.posterUrl != null;
    });

    if (details.posterUrl != null) {
      final path = await ref
          .read(imageStorageProvider)
          .saveNetworkImage(details.posterUrl!, folder: 'posters');
      if (!mounted) return;
      setState(() {
        if (path != null) _imagePath = path;
        _downloadingPoster = false;
      });
    }

    if (!mounted) return;
    AppSnackBar.show(context, 'Informations pré-remplies depuis TMDB.');
  }

  Future<void> _pickWatchDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateVisionnage ?? now,
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Date de visionnage',
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (picked != null) setState(() => _dateVisionnage = picked);
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_genres.isEmpty) {
      setState(() => _genreError = true);
      AppSnackBar.show(
        context,
        'Choisissez au moins un genre.',
        error: true,
      );
      return;
    }

    final user = ref.read(authProvider);
    if (user?.id == null) {
      AppSnackBar.show(context, 'Aucun profil connecté.', error: true);
      return;
    }

    final userId = user!.id!;
    final seen = _vu;
    final titre = Titre(
      id: _existing?.id,
      userId: userId,
      nom: _nomController.text.trim(),
      type: _type,
      genres: _genres.toList(),
      annee: int.tryParse(_anneeController.text.trim()) ?? 0,
      duree: int.tryParse(_dureeController.text.trim()) ?? 0,
      plateforme: _plateforme,
      realisateur: _realisateurController.text.trim(),
      acteurs: _acteursController.text.trim(),
      synopsis: _synopsisController.text.trim(),
      saison: _type == TitreType.serie
          ? int.tryParse(_saisonController.text.trim())
          : null,
      episode: _type == TitreType.serie
          ? int.tryParse(_episodeController.text.trim())
          : null,
      vu: seen,
      note: seen ? _note : null,
      dateVisionnage: seen ? (_dateVisionnage ?? DateTime.now()) : null,
      imagePath: _imagePath,
      tmdbId: _tmdbId,
      dateAjout: _existing?.dateAjout ?? DateTime.now(),
    );

    setState(() => _saving = true);
    try {
      if (_existing == null) {
        final duplicate =
            await ref.read(titreRepositoryProvider).hasDuplicate(
                  userId: userId,
                  nom: titre.nom,
                  annee: titre.annee,
                  tmdbId: titre.tmdbId,
                );
        if (duplicate && mounted) {
          final addAnyway = await showConfirmDialog(
            context,
            title: 'Titre déjà présent',
            message:
                'Un titre similaire existe déjà dans votre collection. L’ajouter quand même ?',
            confirmLabel: 'Ajouter',
          );
          if (!addAnyway) {
            setState(() => _saving = false);
            return;
          }
        }
        await ref.read(titresProvider.notifier).add(titre);
        if (!mounted) return;
        AppSnackBar.show(context, '« ${titre.nom} » ajouté à votre liste.');
      } else {
        await ref.read(titresProvider.notifier).updateTitre(titre);
        if (!mounted) return;
        AppSnackBar.show(context, '« ${titre.nom} » mis à jour.');
      }
      if (mounted) context.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackBar.show(
        context,
        'Impossible d’enregistrer le titre.',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text(widget.isEditing ? 'Modifier le titre' : 'Nouveau titre'),
        actions: [
          TextButton(
            onPressed: _saving || !_ready ? null : _save,
            child: Text(
              _saving ? 'Enregistrement…' : 'Enregistrer',
              style: GoogleFonts.oswald(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: palette.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(palette),
      bottomNavigationBar: _ready && _loadError == null
          ? Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              decoration: BoxDecoration(
                color: palette.background,
                border: Border(
                  top: BorderSide(color: palette.outlineVariant),
                ),
              ),
              child: SafeArea(
                top: false,
                child: PrimaryActionButton(
                  label: widget.isEditing
                      ? 'Enregistrer les modifications'
                      : 'Ajouter à ma liste',
                  icon: Icons.check_rounded,
                  loading: _saving,
                  onPressed: _save,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildBody(AppPalette palette) {
    if (!_ready) {
      if (_loadError != null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _loadError!,
              textAlign: TextAlign.center,
              style: GoogleFonts.oswald(
                fontSize: 14,
                color: palette.error,
              ),
            ),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          _TmdbBanner(onTap: _openTmdbSearch),
          SectionHeader(
            title: 'Affiche',
            padding: const EdgeInsets.only(top: 20, bottom: 10),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PosterPicker(
                imagePath: _imagePath,
                title: _nomController.text,
                downloading: _downloadingPoster,
                onPick: _pickPoster,
                onRemove: () => setState(() => _imagePath = null),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Une affiche rend votre collection plus belle.',
                      style: GoogleFonts.oswald(
                        fontSize: 13,
                        height: 1.45,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _downloadingPoster ? null : _pickPoster,
                      icon: const Icon(Icons.photo_library_outlined, size: 17),
                      label: const Text('Choisir une image'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                    if (_downloadingPoster) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const SizedBox(
                            width: 13,
                            height: 13,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Téléchargement…',
                            style: GoogleFonts.oswald(
                              fontSize: 11,
                              color: palette.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 10),
                    Text(
                      'Facultatif · stockée sur cet appareil.',
                      style: GoogleFonts.oswald(
                        fontSize: 10.5,
                        color: palette.outline,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SectionHeader(
            title: 'Le titre',
            padding: const EdgeInsets.only(top: 26, bottom: 10),
          ),
          AppTextField(
            controller: _nomController,
            label: 'Nom du film ou de la série',
            hint: 'Ex. Dune : Deuxième Partie',
            prefixIcon: Icons.movie_outlined,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            validator: Validators.titreNom,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          SectionLabel('Type de contenu'),
          SegmentedButton<TitreType>(
            segments: const [
              ButtonSegment(
                value: TitreType.film,
                label: Text('Film'),
                icon: Icon(Icons.movie_outlined, size: 16),
              ),
              ButtonSegment(
                value: TitreType.serie,
                label: Text('Série'),
                icon: Icon(Icons.live_tv_outlined, size: 16),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (selection) {
              setState(() => _type = selection.first);
            },
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: palette.secondaryContainer,
              selectedForegroundColor: palette.onSecondaryContainer,
              foregroundColor: palette.onSurfaceVariant,
              side: BorderSide(color: palette.outlineVariant),
              textStyle: GoogleFonts.oswald(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 16),
          GenreSelector(
            selected: _genres,
            onChanged: (genres) {
              setState(() {
                _genres = genres;
                _genreError = false;
              });
            },
          ),
          if (_genreError)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Sélectionnez au moins un genre.',
                style: GoogleFonts.oswald(fontSize: 12, color: palette.error),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _anneeController,
                  label: 'Année',
                  hint: '2024',
                  prefixIcon: Icons.calendar_today_outlined,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                  validator: Validators.year,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppTextField(
                  controller: _dureeController,
                  label: _type == TitreType.serie
                      ? 'Durée / épisode'
                      : 'Durée (min)',
                  hint: '120',
                  prefixIcon: Icons.timer_outlined,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                  validator: Validators.duration,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppDropdownField<String>(
            value: _plateforme,
            items: kPlatforms,
            label: 'Plateforme',
            onChanged: (value) {
              if (value != null) setState(() => _plateforme = value);
            },
          ),
          if (_type == TitreType.serie) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _saisonController,
                    label: 'Saison (optionnel)',
                    hint: '1',
                    prefixIcon: Icons.video_library_outlined,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    controller: _episodeController,
                    label: 'Épisode (optionnel)',
                    hint: '1',
                    prefixIcon: Icons.playlist_play_rounded,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                  ),
                ),
              ],
            ),
          ],
          SectionHeader(
            title: 'Détails',
            padding: const EdgeInsets.only(top: 26, bottom: 10),
          ),
          AppTextField(
            controller: _realisateurController,
            label: _type == TitreType.serie
                ? 'Création / réalisation'
                : 'Réalisation',
            hint: 'Ex. Denis Villeneuve',
            prefixIcon: Icons.theater_comedy_outlined,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _acteursController,
            label: 'Acteurs principaux',
            hint: 'Séparés par des virgules',
            prefixIcon: Icons.groups_2_outlined,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _synopsisController,
            label: 'Synopsis',
            hint: 'Résumé de l’histoire…',
            maxLines: 5,
            minLines: 3,
            textCapitalization: TextCapitalization.sentences,
          ),
          SectionHeader(
            title: 'Mon suivi',
            padding: const EdgeInsets.only(top: 26, bottom: 10),
          ),
          Container(
            decoration: BoxDecoration(
              color: palette.surfaceLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.outlineVariant),
            ),
            child: SwitchListTile.adaptive(
              value: _vu,
              onChanged: (value) {
                setState(() {
                  _vu = value;
                  if (value) {
                    _dateVisionnage ??= DateTime.now();
                  }
                });
              },
              title: Text(
                'Déjà vu',
                style: GoogleFonts.oswald(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: palette.onSurface,
                ),
              ),
              subtitle: Text(
                _vu
                    ? 'Ce titre apparaîtra dans « Déjà vus ».'
                    : 'Ce titre restera dans « À voir ».',
                style: GoogleFonts.oswald(
                  fontSize: 11.5,
                  color: palette.onSurfaceVariant,
                ),
              ),
              secondary: Icon(
                _vu
                    ? Icons.check_circle_rounded
                    : Icons.bookmark_border_rounded,
                color: _vu ? palette.success : palette.onSurfaceVariant,
              ),
            ),
          ),
          if (_vu) ...[
            const SizedBox(height: 16),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionLabel('Ma note'),
                  Row(
                    children: [
                      Text(
                        formatNote(_note),
                        style: GoogleFonts.anton(
                          fontSize: 38,
                          height: 0.95,
                          color: palette.secondary,
                        ),
                      ),
                      Text(
                        ' / 5',
                        style: GoogleFonts.oswald(
                          fontSize: 13,
                          color: palette.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      if (_note != null)
                        TextButton(
                          onPressed: () => setState(() => _note = null),
                          child: const Text('Effacer'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  StarRating(
                    value: _note,
                    size: 32,
                    spacing: 6,
                    onChanged: (value) => setState(() => _note = value),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: _pickWatchDate,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: palette.surfaceLow,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: palette.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.event_available_outlined,
                            size: 18,
                            color: palette.onSurfaceVariant,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Date de visionnage',
                              style: GoogleFonts.oswald(
                                fontSize: 13.5,
                                color: palette.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Text(
                            formatShortDate(_dateVisionnage),
                            style: GoogleFonts.oswald(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: palette.onSurface,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: palette.outline,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TmdbBanner extends StatelessWidget {
  const _TmdbBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                palette.primary.withValues(alpha: 0.16),
                palette.secondary.withValues(alpha: 0.12),
              ],
            ),
            border: Border.all(
              color: palette.primary.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 20,
                  color: palette.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Remplir avec TMDB',
                      style: GoogleFonts.oswald(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: palette.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Recherchez un film ou une série et pré-remplissez la fiche.',
                      style: GoogleFonts.oswald(
                        fontSize: 11.5,
                        height: 1.35,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: palette.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PosterPicker extends StatelessWidget {
  const _PosterPicker({
    required this.imagePath,
    required this.title,
    required this.downloading,
    required this.onPick,
    required this.onRemove,
  });

  final String? imagePath;
  final String title;
  final bool downloading;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return SizedBox(
      width: 118,
      child: Column(
        children: [
          GestureDetector(
            onTap: downloading ? null : onPick,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 118,
                height: 172,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PosterImage(
                      path: imagePath,
                      title: title,
                      showTitleFallback: true,
                    ),
                    if (downloading)
                      ColoredBox(
                        color: Colors.black.withValues(alpha: 0.45),
                        child: const Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          if (imagePath != null && imagePath!.isNotEmpty)
            TextButton.icon(
              onPressed: downloading ? null : onRemove,
              icon: Icon(
                Icons.close_rounded,
                size: 14,
                color: palette.error,
              ),
              label: Text(
                'Retirer',
                style: TextStyle(fontSize: 11, color: palette.error),
              ),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 26),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            )
          else
            Text(
              'Aucune affiche',
              style: GoogleFonts.oswald(
                fontSize: 10.5,
                color: palette.outline,
              ),
            ),
        ],
      ),
    );
  }
}

class _TmdbSearchSheet extends ConsumerStatefulWidget {
  const _TmdbSearchSheet();

  @override
  ConsumerState<_TmdbSearchSheet> createState() => _TmdbSearchSheetState();
}

class _TmdbSearchSheetState extends ConsumerState<_TmdbSearchSheet> {
  final _searchController = TextEditingController();
  final _keyController = TextEditingController();

  Timer? _debounce;
  List<TmdbSearchResult> _results = const [];
  bool _searching = false;
  int? _loadingId;
  bool _showKeyField = false;
  String? _error;
  bool _keySaved = false;

  TmdbService get _service => ref.read(tmdbServiceProvider);

  @override
  void initState() {
    super.initState();
    _showKeyField = !_service.hasCredentials;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _keyController.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 450),
      () => _search(value),
    );
  }

  Future<void> _search([String? value]) async {
    final query = (value ?? _searchController.text).trim();
    if (query.length < 2) return;
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final results = await _service.search(query);
      if (!mounted) return;
      setState(() {
        _results = results;
        _searching = false;
        _showKeyField = false;
      });
    } on TmdbException catch (error) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _error = error.message;
        if (error.missingKey) _showKeyField = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _error = 'Recherche impossible. Réessayez.';
      });
    }
  }

  Future<void> _saveKey() async {
    final key = _keyController.text.trim();
    if (key.isEmpty) {
      setState(() => _error = 'Collez votre clé API TMDB.');
      return;
    }
    await _service.saveManualKey(key);
    if (!mounted) return;
    setState(() {
      _keySaved = true;
      _showKeyField = false;
      _error = null;
    });
    if (_searchController.text.trim().length >= 2) {
      await _search();
    }
  }

  Future<void> _select(TmdbSearchResult result) async {
    if (_loadingId != null) return;
    setState(() {
      _loadingId = result.id;
      _error = null;
    });
    try {
      final details = await _service.details(result);
      if (!mounted) return;
      Navigator.of(context).pop(details);
    } on TmdbException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingId = null;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingId = null;
        _error = 'Impossible de charger les détails de ce titre.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 16 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rechercher sur TMDB',
            style: GoogleFonts.anton(
              fontSize: 25,
              color: palette.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Les informations et l’affiche seront importées sur cet appareil.',
            style: GoogleFonts.oswald(
              fontSize: 12.5,
              height: 1.4,
              color: palette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _searchController,
            autofocus: _service.hasCredentials,
            onChanged: _onChanged,
            onSubmitted: _search,
            textInputAction: TextInputAction.search,
            style: GoogleFonts.oswald(
              fontSize: 14.5,
              color: palette.onSurface,
            ),
            decoration: InputDecoration(
              hintText: 'Titre d’un film ou d’une série…',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _searching
                  ? const Padding(
                      padding: EdgeInsets.all(13),
                      child: SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : IconButton(
                      onPressed: _search,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                    ),
            ),
          ),
          if (_showKeyField) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: palette.surfaceLow,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: palette.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Clé API TMDB requise',
                    style: GoogleFonts.oswald(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Créez une clé gratuite sur themoviedb.org (Paramètres → API), '
                    'puis collez-la ici. Elle reste stockée sur votre téléphone.',
                    style: GoogleFonts.oswald(
                      fontSize: 11.5,
                      height: 1.4,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _keyController,
                    obscureText: false,
                    style: GoogleFonts.oswald(
                      fontSize: 13,
                      color: palette.onSurface,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Clé API v3',
                      prefixIcon: Icon(Icons.vpn_key_outlined, size: 19),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saveKey,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 42),
                      ),
                      child: const Text('Enregistrer la clé'),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: palette.errorContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _error!,
                style: GoogleFonts.oswald(
                  fontSize: 12,
                  color: palette.onErrorContainer,
                ),
              ),
            ),
          ],
          if (_keySaved)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Clé enregistrée. La recherche est maintenant active.',
                style: GoogleFonts.oswald(
                  fontSize: 11.5,
                  color: palette.success,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Flexible(
            child: _results.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        _searching
                            ? 'Recherche en cours…'
                            : 'Tapez au moins deux caractères pour lancer la recherche.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.oswald(
                          fontSize: 12.5,
                          color: palette.outline,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: _results.length,
                    separatorBuilder: (_, __) => Divider(
                      color: palette.outlineVariant.withValues(alpha: 0.5),
                    ),
                    itemBuilder: (context, index) {
                      final result = _results[index];
                      final loading = _loadingId == result.id;
                      return InkWell(
                        onTap: loading ? null : () => _select(result),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 2,
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: SizedBox(
                                  width: 46,
                                  height: 68,
                                  child: PosterImage(
                                    path: result.posterUrl,
                                    title: result.title,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      result.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.oswald(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w600,
                                        color: palette.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      result.subtitle,
                                      style: GoogleFonts.oswald(
                                        fontSize: 11.5,
                                        color: palette.onSurfaceVariant,
                                      ),
                                    ),
                                    if (result.overview.trim().isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        result.overview,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.oswald(
                                          fontSize: 10.5,
                                          height: 1.35,
                                          color: palette.outline,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (loading)
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              else
                                Icon(
                                  Icons.add_circle_outline_rounded,
                                  color: palette.primary,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
```

## `lib/services/image_storage_service.dart`

```dart
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Copie les images choisies ou téléchargées dans le stockage privé de
/// l'application afin qu'elles restent disponibles hors ligne.
class ImageStorageService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickImage({
    String folder = 'posters',
    bool fromCamera = false,
  }) async {
    final file = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 88,
    );
    if (file == null) return null;
    return _copyToAppFolder(file.path, folder);
  }

  Future<String?> saveNetworkImage(
    String url, {
    String folder = 'posters',
  }) async {
    if (url.trim().isEmpty) return null;
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        return null;
      }
      final directory = await _folder(folder);
      final extension = _safeExtension(url);
      final destination = p.join(
        directory.path,
        '${DateTime.now().microsecondsSinceEpoch}$extension',
      );
      final file = File(destination);
      await file.writeAsBytes(response.bodyBytes, flush: true);
      return file.path;
    } catch (_) {
      return null;
    }
  }

  Future<String> _copyToAppFolder(String source, String folder) async {
    final directory = await _folder(folder);
    final extension = _safeExtension(source);
    final destination = p.join(
      directory.path,
      '${DateTime.now().microsecondsSinceEpoch}$extension',
    );
    final copied = await File(source).copy(destination);
    return copied.path;
  }

  Future<Directory> _folder(String folder) async {
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory(p.join(root.path, 'showflix', folder));
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  String _safeExtension(String path) {
    final extension = p.extension(path).toLowerCase();
    const allowed = {'.jpg', '.jpeg', '.png', '.webp', '.heic'};
    return allowed.contains(extension) ? extension : '.jpg';
  }

  Future<void> deleteIfLocal(String? path) async {
    if (path == null || path.isEmpty) return;
    if (!p.isAbsolute(path)) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Le fichier peut déjà avoir été supprimé par le système.
    }
  }
}
```

## `lib/services/tmdb_service.dart`

```dart
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_config.dart';
import '../core/text_utils.dart';
import '../data/models/titre.dart';

class TmdbException implements Exception {
  const TmdbException(this.message, {this.missingKey = false});
  final String message;
  final bool missingKey;

  @override
  String toString() => message;
}

class TmdbSearchResult {
  const TmdbSearchResult({
    required this.id,
    required this.type,
    required this.title,
    required this.year,
    required this.posterUrl,
    required this.overview,
    required this.voteAverage,
  });

  final int id;
  final TitreType type;
  final String title;
  final int? year;
  final String? posterUrl;
  final String overview;
  final double voteAverage;

  String get subtitle {
    final parts = <String>[
      type.label,
      if (year != null) year.toString(),
      if (voteAverage > 0) '★ ${voteAverage.toStringAsFixed(1)}',
    ];
    return parts.join(' · ');
  }
}

class TmdbTitleDetails {
  const TmdbTitleDetails({
    required this.searchResult,
    required this.synopsis,
    required this.genres,
    required this.duration,
    required this.director,
    required this.actors,
    required this.platform,
    required this.posterUrl,
    this.saison,
    this.episode,
  });

  final TmdbSearchResult searchResult;
  final String synopsis;
  final List<String> genres;
  final int duration;
  final String director;
  final String actors;
  final String platform;
  final String? posterUrl;
  final int? saison;
  final int? episode;
}

class TmdbService {
  TmdbService(this._preferences);

  final SharedPreferences _preferences;

  String get _manualKey =>
      _preferences.getString(ApiConfig.tmdbKeyPreference)?.trim() ?? '';

  String get _apiKey =>
      _manualKey.isNotEmpty ? _manualKey : ApiConfig.tmdbApiKey;

  bool get hasCredentials =>
      _apiKey.isNotEmpty || ApiConfig.tmdbReadToken.isNotEmpty;

  bool get isUsingManualKey => _manualKey.isNotEmpty;

  Future<void> saveManualKey(String key) async {
    final cleaned = key.trim();
    if (cleaned.isEmpty) {
      await _preferences.remove(ApiConfig.tmdbKeyPreference);
    } else {
      await _preferences.setString(ApiConfig.tmdbKeyPreference, cleaned);
    }
  }

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        if (ApiConfig.tmdbReadToken.isNotEmpty)
          'Authorization': 'Bearer ${ApiConfig.tmdbReadToken}',
      };

  Map<String, String> _queryParameters(Map<String, String> extra) => {
        'language': 'fr-FR',
        if (ApiConfig.tmdbReadToken.isEmpty) 'api_key': _apiKey,
        ...extra,
      };

  Future<List<TmdbSearchResult>> search(String query) async {
    final cleaned = query.trim();
    if (cleaned.isEmpty) return const [];
    if (!hasCredentials) {
      throw const TmdbException(
        'Ajoutez votre clé API TMDB dans les réglages pour utiliser la '
        'recherche automatique.',
        missingKey: true,
      );
    }

    final uri = Uri.https(
      'api.themoviedb.org',
      '/3/search/multi',
      _queryParameters({
        'query': cleaned,
        'include_adult': 'false',
        'page': '1',
      }),
    );

    final payload = await _getJson(uri);
    final results = payload['results'];
    if (results is! List) return const [];

    return results
        .whereType<Map<String, dynamic>>()
        .where((item) {
          final type = item['media_type'];
          return type == 'movie' || type == 'tv';
        })
        .map((item) {
          final type = TitreType.fromTmdb(item['media_type'] as String?);
          final title = (item['title'] ?? item['name'] ?? '').toString();
          final date = (item['release_date'] ?? item['first_air_date'] ?? '')
              .toString();
          final posterPath = item['poster_path'] as String?;
          return TmdbSearchResult(
            id: (item['id'] as num).toInt(),
            type: type,
            title: title,
            year: date.length >= 4 ? int.tryParse(date.substring(0, 4)) : null,
            posterUrl: posterPath == null
                ? null
                : '${ApiConfig.tmdbImageBase}$posterPath',
            overview: (item['overview'] ?? '').toString(),
            voteAverage:
                (item['vote_average'] as num?)?.toDouble() ?? 0,
          );
        })
        .where((item) => item.title.trim().isNotEmpty)
        .toList();
  }

  Future<TmdbTitleDetails> details(TmdbSearchResult result) async {
    final uri = Uri.https(
      'api.themoviedb.org',
      '/3/${result.type.tmdbValue}/${result.id}',
      _queryParameters({'append_to_response': 'credits'}),
    );
    final payload = await _getJson(uri);

    final rawGenres = payload['genres'];
    final genres = <String>[];
    if (rawGenres is List) {
      for (final genre in rawGenres) {
        if (genre is Map && genre['name'] != null) {
          final mapped = _mapGenre(genre['name'].toString());
          if (!genres.contains(mapped)) genres.add(mapped);
        }
      }
    }

    var duration = 0;
    if (result.type == TitreType.film) {
      duration = (payload['runtime'] as num?)?.toInt() ?? 0;
    } else {
      final runtimes = payload['episode_run_time'];
      if (runtimes is List && runtimes.isNotEmpty) {
        duration = (runtimes.first as num?)?.toInt() ?? 0;
      }
      duration = duration > 0 ? duration : 45;
    }

    final credits = payload['credits'];
    var director = '';
    final actors = <String>[];

    final createdBy = payload['created_by'];
    if (result.type == TitreType.serie && createdBy is List) {
      director = createdBy
          .whereType<Map>()
          .map((item) => item['name']?.toString() ?? '')
          .where((name) => name.isNotEmpty)
          .take(3)
          .join(', ');
    }

    if (credits is Map) {
      final crew = credits['crew'];
      if (director.isEmpty && crew is List) {
        director = crew
            .whereType<Map>()
            .where((member) => member['job'] == 'Director')
            .map((member) => member['name']?.toString() ?? '')
            .where((name) => name.isNotEmpty)
            .take(2)
            .join(', ');
      }
      final cast = credits['cast'];
      if (cast is List) {
        actors.addAll(
          cast
              .whereType<Map>()
              .map((member) => member['name']?.toString() ?? '')
              .where((name) => name.isNotEmpty)
              .take(6),
        );
      }
    }

    final platform = await _fetchPlatform(result);

    return TmdbTitleDetails(
      searchResult: result,
      synopsis: (payload['overview'] ?? '').toString().trim(),
      genres: genres,
      duration: duration > 0 ? duration : (result.type == TitreType.serie ? 45 : 120),
      director: director,
      actors: actors.join(', '),
      platform: platform,
      posterUrl: result.posterUrl,
      saison: result.type == TitreType.serie ? 1 : null,
      episode: result.type == TitreType.serie ? 1 : null,
    );
  }

  Future<String> _fetchPlatform(TmdbSearchResult result) async {
    try {
      final uri = Uri.https(
        'api.themoviedb.org',
        '/3/${result.type.tmdbValue}/${result.id}/watch/providers',
        _queryParameters(const {}),
      );
      final payload = await _getJson(uri);
      final results = payload['results'];
      if (results is Map) {
        final providers = _providerNames(results['FR']) ??
            _providerNames(results['US']) ??
            _providerNames(results.values.firstWhere(
              (value) => value is Map,
              orElse: () => null,
            ));
        if (providers != null && providers.isNotEmpty) {
          return _mapPlatform(providers.first);
        }
      }
    } catch (_) {
      // Les fournisseurs ne sont pas indispensables au pré-remplissage.
    }
    return 'Autre';
  }

  List<String>? _providerNames(Object? region) {
    if (region is! Map) return null;
    for (final key in ['flatrate', 'free', 'ads']) {
      final list = region[key];
      if (list is List && list.isNotEmpty) {
        final names = list
            .whereType<Map>()
            .map((item) => item['provider_name']?.toString() ?? '')
            .where((name) => name.isNotEmpty)
            .toList();
        if (names.isNotEmpty) return names;
      }
    }
    return null;
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    try {
      final response = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 20));
      if (response.statusCode == 401) {
        throw const TmdbException(
          'Clé TMDB invalide. Vérifiez-la dans les réglages.',
        );
      }
      if (response.statusCode == 429) {
        throw const TmdbException(
          'Trop de requêtes TMDB. Réessayez dans quelques secondes.',
        );
      }
      if (response.statusCode != 200) {
        throw TmdbException(
          'TMDB est indisponible (erreur ${response.statusCode}).',
        );
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) return decoded;
      return <String, dynamic>{};
    } on TmdbException {
      rethrow;
    } catch (_) {
      throw const TmdbException(
        'Connexion impossible. Vérifiez votre réseau et réessayez.',
      );
    }
  }

  String _mapGenre(String raw) {
    final normalized = normalizeText(raw);
    if (normalized.contains('science') || normalized.contains('sci-fi')) {
      return 'Science-Fiction';
    }
    if (normalized.contains('animation')) return 'Animation';
    if (normalized.contains('comed')) return 'Comédie';
    if (normalized.contains('crime')) return 'Crime';
    if (normalized.contains('document')) return 'Documentaire';
    if (normalized.contains('drame') || normalized.contains('drama')) {
      return 'Drame';
    }
    if (normalized.contains('famille') || normalized.contains('family')) {
      return 'Famille';
    }
    if (normalized.contains('fantast')) return 'Fantastique';
    if (normalized.contains('guerre') || normalized.contains('war')) {
      return 'Guerre';
    }
    if (normalized.contains('histoire') || normalized.contains('history')) {
      return 'Histoire';
    }
    if (normalized.contains('horreur') || normalized.contains('horror')) {
      return 'Horreur';
    }
    if (normalized.contains('musique') || normalized.contains('music')) {
      return 'Musique';
    }
    if (normalized.contains('myst')) return 'Mystère';
    if (normalized.contains('romance')) return 'Romance';
    if (normalized.contains('thriller') || normalized.contains('suspense')) {
      return 'Thriller';
    }
    if (normalized.contains('western')) return 'Western';
    if (normalized.contains('action') || normalized.contains('aventure')) {
      return normalized.contains('aventure') ? 'Aventure' : 'Action';
    }
    return raw;
  }

  String _mapPlatform(String raw) {
    final normalized = normalizeText(raw);
    for (final platform in kPlatforms) {
      final candidate = normalizeText(platform);
      if (normalized.contains(candidate) || candidate.contains(normalized)) {
        return platform;
      }
    }
    if (normalized.contains('amazon') || normalized.contains('prime')) {
      return 'Prime Video';
    }
    if (normalized.contains('disney')) return 'Disney+';
    if (normalized.contains('apple')) return 'Apple TV+';
    if (normalized.contains('canal')) return 'Canal+';
    if (normalized.contains('paramount')) return 'Paramount+';
    return 'Autre';
  }
}
```

## `lib/widgets/app_buttons.dart`

```dart
import 'package:flutter/material.dart';

import '../core/app_palette.dart';

class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.loading = false,
    this.height = 52,
    this.expand = true,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = SizedBox(
      height: height,
      width: expand ? double.infinity : null,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
      ),
    );
    return expand ? button : button;
  }
}

class SecondaryActionButton extends StatelessWidget {
  const SecondaryActionButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.height = 48,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SurfaceIconButton extends StatelessWidget {
  const SurfaceIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 40,
    this.iconSize = 20,
    this.tooltip,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final String? tooltip;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final button = Material(
      color: background ?? palette.surfaceLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(color: palette.outlineVariant),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: iconSize,
            color: foreground ?? palette.onSurface,
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}
```

## `lib/widgets/app_fields.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key, this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.oswald(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: palette.onSurfaceVariant,
            ),
          ),
          if (required)
            Text(
              ' *',
              style: GoogleFonts.oswald(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: palette.secondary,
              ),
            ),
        ],
      ),
    );
  }
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.readOnly = false,
    this.onTap,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.sentences,
    this.autofocus = false,
    this.focusNode,
    this.fillColor,
    this.contentPadding,
    this.textStyle,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final int maxLines;
  final int? minLines;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final bool readOnly;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final bool autofocus;
  final FocusNode? focusNode;
  final Color? fillColor;
  final EdgeInsets? contentPadding;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) FieldLabel(label!),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          maxLines: maxLines,
          minLines: minLines,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onFieldSubmitted,
          readOnly: readOnly,
          onTap: onTap,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          autofocus: autofocus,
          focusNode: focusNode,
          style: textStyle ??
              GoogleFonts.oswald(
                fontSize: 15,
                color: palette.onSurface,
              ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon:
                prefixIcon == null ? null : Icon(prefixIcon, size: 20),
            suffixIcon: suffix,
            fillColor: fillColor,
            contentPadding: contentPadding,
          ),
        ),
      ],
    );
  }
}

class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.label,
    this.hint,
  });

  final T value;
  final List<T> items;
  final ValueChanged<T?> onChanged;
  final String? label;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) FieldLabel(label!),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    item.toString(),
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.oswald(
                      fontSize: 15,
                      color: palette.onSurface,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
          hint: hint == null ? null : Text(hint!),
          style: GoogleFonts.oswald(fontSize: 15, color: palette.onSurface),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 20,
            color: palette.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
```

## `lib/widgets/app_snackbar.dart`

```dart
import 'package:flutter/material.dart';

import '../core/app_palette.dart';

abstract final class AppSnackBar {
  static void show(
    BuildContext context,
    String message, {
    bool error = false,
    SnackBarAction? action,
  }) {
    final palette = AppPalette.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                error
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                size: 20,
                color: error ? palette.error : palette.success,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
          action: action,
        ),
      );
  }
}
```

## `lib/widgets/auth_widgets.dart`

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';

class AuthHero extends StatelessWidget {
  const AuthHero({
    super.key,
    required this.asset,
    this.height = 330,
    this.alignment = Alignment.topCenter,
  });

  final String asset;
  final double height;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            asset,
            fit: BoxFit.cover,
            alignment: alignment,
            errorBuilder: (_, __, ___) => Container(
              decoration: const BoxDecoration(gradient: BrandColors.gradient),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  (isDark ? Colors.black : Colors.white)
                      .withValues(alpha: isDark ? 0.42 : 0.28),
                  (isDark ? Colors.black : Colors.white)
                      .withValues(alpha: isDark ? 0.18 : 0.10),
                  palette.background.withValues(alpha: 0.55),
                  palette.background,
                ],
                stops: const [0, 0.38, 0.78, 1],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RememberMeTile extends StatelessWidget {
  const RememberMeTile({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: value,
                onChanged: (next) => onChanged(next ?? false),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Se souvenir de moi',
                style: GoogleFonts.oswald(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: palette.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthDividerLabel extends StatelessWidget {
  const AuthDividerLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: GoogleFonts.oswald(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: palette.onSurfaceVariant,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}
```

## `lib/widgets/avatar_view.dart`

```dart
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
```

## `lib/widgets/confirm_dialog.dart`

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';
import 'app_buttons.dart';

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String cancelLabel = 'Annuler',
  String confirmLabel = 'Confirmer',
  bool destructive = false,
}) async {
  final palette = AppPalette.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: destructive ? palette.error : palette.primary,
            ),
            child: Text(
              confirmLabel,
              style: GoogleFonts.oswald(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

class DeleteConfirmSheet extends StatelessWidget {
  const DeleteConfirmSheet({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel = 'Supprimer',
  });

  final String title;
  final String message;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: palette.errorContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.delete_outline_rounded, color: palette.error),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.anton(fontSize: 24, color: palette.onSurface),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: GoogleFonts.oswald(
                fontSize: 15,
                height: 1.45,
                color: palette.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: SecondaryActionButton(
                    label: 'Annuler',
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.error,
                        foregroundColor: palette.onError,
                      ),
                      child: Text(confirmLabel),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

## `lib/widgets/empty_state.dart`

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';
import 'app_buttons.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.actionIcon = Icons.add_rounded,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData actionIcon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 24,
          vertical: compact ? 24 : 40,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: compact ? 64 : 84,
              height: compact ? 64 : 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    palette.primary.withValues(alpha: 0.16),
                    palette.secondary.withValues(alpha: 0.16),
                  ],
                ),
                border: Border.all(
                  color: palette.secondary.withValues(alpha: 0.25),
                ),
              ),
              child: Icon(
                icon,
                size: compact ? 28 : 38,
                color: palette.primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.anton(
                fontSize: compact ? 20 : 25,
                height: 1.15,
                color: palette.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.oswald(
                fontSize: 14,
                height: 1.5,
                color: palette.onSurfaceVariant,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 22),
              SizedBox(
                width: compact ? 220 : 250,
                child: PrimaryActionButton(
                  label: actionLabel!,
                  icon: actionIcon,
                  onPressed: onAction,
                  height: 46,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
```

## `lib/widgets/genre_selector.dart`

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';
import '../data/models/titre.dart';
import 'app_buttons.dart';
import 'app_fields.dart';

class GenreSelector extends StatelessWidget {
  const GenreSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.label = 'Genre',
  });

  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final String label;

  Future<void> _open(BuildContext context) async {
    final result = await showGenreSelectorSheet(
      context,
      selected: selected,
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label, required: true),
        InkWell(
          onTap: () => _open(context),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: palette.surfaceLowest,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: palette.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: selected.isEmpty
                      ? Text(
                          'Choisir un ou plusieurs genres',
                          style: GoogleFonts.oswald(
                            fontSize: 15,
                            color: palette.outline,
                          ),
                        )
                      : Wrap(
                          spacing: 6,
                          runSpacing: 5,
                          children: [
                            for (final genre in selected)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.secondaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  genre,
                                  style: GoogleFonts.oswald(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: palette.onSecondaryContainer,
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: palette.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Future<Set<String>?> showGenreSelectorSheet(
  BuildContext context, {
  required Set<String> selected,
  String title = 'Genres',
}) {
  final palette = AppPalette.of(context);
  var working = {...selected};
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                20 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.anton(
                            fontSize: 24,
                            color: palette.onSurface,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => working.clear()),
                        child: const Text('Tout effacer'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final genre in kGenres)
                            FilterChip(
                              selected: working.contains(genre),
                              onSelected: (value) {
                                setState(() {
                                  if (value) {
                                    working.add(genre);
                                  } else {
                                    working.remove(genre);
                                  }
                                });
                              },
                              avatar: working.contains(genre)
                                  ? Icon(
                                      Icons.check_rounded,
                                      size: 15,
                                      color: palette.secondary,
                                    )
                                  : null,
                              label: Text(genre),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryActionButton(
                      label: working.isEmpty
                          ? 'Aucun genre sélectionné'
                          : 'Valider (${working.length})',
                      icon: Icons.check_rounded,
                      onPressed: () =>
                          Navigator.of(sheetContext).pop({...working}),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Future<Set<String>?> showGenreFilterSheet(
  BuildContext context, {
  required List<String> genres,
  required Map<String, int> counts,
  required Set<String> selected,
}) {
  final palette = AppPalette.of(context);
  var working = {...selected};
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                20 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Filtrer par genre',
                          style: GoogleFonts.anton(
                            fontSize: 24,
                            color: palette.onSurface,
                          ),
                        ),
                      ),
                      if (working.isNotEmpty)
                        TextButton(
                          onPressed: () => setState(() => working.clear()),
                          child: const Text('Effacer'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Touchez un ou plusieurs genres à afficher.',
                    style: GoogleFonts.oswald(
                      fontSize: 13,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (genres.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'Ajoutez des titres pour voir apparaître vos genres.',
                        style: GoogleFonts.oswald(
                          fontSize: 14,
                          color: palette.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: SingleChildScrollView(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final genre in genres)
                              FilterChip(
                                selected: working.contains(genre),
                                onSelected: (value) {
                                  setState(() {
                                    if (value) {
                                      working.add(genre);
                                    } else {
                                      working.remove(genre);
                                    }
                                  });
                                },
                                label: Text(
                                  '${genre}${counts[genre] == null ? '' : ' · ${counts[genre]}'}',
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryActionButton(
                      label: 'Afficher les titres',
                      icon: Icons.tune_rounded,
                      onPressed: () =>
                          Navigator.of(sheetContext).pop({...working}),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: TextButton(
                      onPressed: () =>
                          Navigator.of(sheetContext).pop(<String>{}),
                      child: const Text('Réinitialiser le filtre'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
```

## `lib/widgets/info_row.dart`

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';

class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 17, color: palette.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.oswald(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w400,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                flex: 2,
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.oswald(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? palette.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(color: palette.outlineVariant.withValues(alpha: 0.55)),
      ],
    );
  }
}
```

## `lib/widgets/poster_image.dart`

```dart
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
```

## `lib/widgets/section_header.dart`

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onTrailingTap,
    this.padding = const EdgeInsets.only(top: 26, bottom: 12),
  });

  final String title;
  final String? trailing;
  final VoidCallback? onTrailingTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.anton(
                fontSize: 21,
                height: 1.15,
                color: palette.onSurface,
              ),
            ),
          ),
          if (trailing != null)
            InkWell(
              onTap: onTrailingTap,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 3,
                ),
                child: Text(
                  trailing!,
                  style: GoogleFonts.oswald(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.oswald(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.1,
          color: palette.secondary,
        ),
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: child,
    );
  }
}
```

## `lib/widgets/shared_list_dialogs.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';
import '../data/models/shared_list.dart';
import '../data/models/titre.dart';
import '../providers/app_providers.dart';
import '../providers/auth_provider.dart';
import '../providers/social_providers.dart';
import 'app_fields.dart';
import 'app_snackbar.dart';

Future<SharedList?> showCreateSharedListDialog(
  BuildContext context,
  WidgetRef ref, {
  bool defaultPublic = true,
}) {
  return showDialog<SharedList>(
    context: context,
    builder: (_) => _CreateSharedListDialog(
      ref: ref,
      defaultPublic: defaultPublic,
    ),
  );
}

class _CreateSharedListDialog extends StatefulWidget {
  const _CreateSharedListDialog({required this.ref, required this.defaultPublic});

  final WidgetRef ref;
  final bool defaultPublic;

  @override
  State<_CreateSharedListDialog> createState() => _CreateSharedListDialogState();
}

class _CreateSharedListDialogState extends State<_CreateSharedListDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isPublic = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _isPublic = widget.defaultPublic;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final user = widget.ref.read(authProvider);
    if (user?.id == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final list = await widget.ref
          .read(sharedListRepositoryProvider)
          .create(
            ownerId: user!.id!,
            nom: _nameController.text,
            description: _descriptionController.text,
            isPublic: _isPublic,
          );
      widget.ref.invalidate(mySharedListsProvider);
      if (!mounted) return;
      Navigator.of(context).pop(list);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Impossible de créer la liste.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return AlertDialog(
      title: const Text('Nouvelle liste partagée'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Donnez un nom à cette sélection. Vos amis pourront la consulter '
                'et importer les titres dans leur propre liste.',
                style: GoogleFonts.oswald(
                  fontSize: 13.5,
                  height: 1.45,
                  color: palette.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              AppTextField(
                controller: _nameController,
                label: 'Nom de la liste',
                hint: 'Ex. Soirée science-fiction',
                textInputAction: TextInputAction.next,
                autofocus: true,
                validator: (value) {
                  final name = value?.trim() ?? '';
                  if (name.isEmpty) return 'Nom obligatoire.';
                  if (name.length > 60) return '60 caractères maximum.';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _descriptionController,
                label: 'Description (optionnelle)',
                hint: 'Quelques mots sur cette sélection',
                maxLines: 2,
              ),
              const SizedBox(height: 10),
              SwitchListTile.adaptive(
                value: _isPublic,
                onChanged: (value) => setState(() => _isPublic = value),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Visible par mes amis',
                  style: GoogleFonts.oswald(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: palette.onSurface,
                  ),
                ),
                subtitle: Text(
                  _isPublic
                      ? 'Les autres profils peuvent la consulter.'
                      : 'Vous seul pouvez la consulter.',
                  style: GoogleFonts.oswald(
                    fontSize: 11.5,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 4),
                Text(
                  _error!,
                  style: GoogleFonts.oswald(
                    fontSize: 12,
                    color: palette.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _saving ? null : _create,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 18),
          ),
          child: _saving
              ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Créer la liste'),
        ),
      ],
    );
  }
}

Future<void> showAddToSharedListSheet(
  BuildContext context,
  WidgetRef ref,
  Titre titre,
) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return Consumer(
        builder: (context, sheetRef, _) {
          final palette = AppPalette.of(context);
          final listsAsync = sheetRef.watch(mySharedListsProvider);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ajouter à une liste partagée',
                    style: GoogleFonts.anton(
                      fontSize: 23,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    titre.nom,
                    style: GoogleFonts.oswald(
                      fontSize: 13,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ActionRowButton(
                    icon: Icons.add_rounded,
                    label: 'Créer une nouvelle liste',
                    onTap: () async {
                      final list = await showCreateSharedListDialog(
                        sheetContext,
                        sheetRef,
                      );
                      if (list?.id == null) return;
                      await sheetRef.read(sharedListRepositoryProvider).addTitre(
                            listId: list!.id!,
                            titre: titre,
                          );
                      sheetRef.invalidate(mySharedListsProvider);
                      sheetRef.invalidate(sharedListDetailProvider);
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop(true);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: listsAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (_, __) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          'Impossible de charger vos listes.',
                          style: GoogleFonts.oswald(color: palette.error),
                        ),
                      ),
                      data: (lists) {
                        if (lists.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Text(
                              'Vous n’avez encore aucune liste. Créez-en une '
                              'pour partager cette sélection.',
                              style: GoogleFonts.oswald(
                                fontSize: 13.5,
                                height: 1.45,
                                color: palette.onSurfaceVariant,
                              ),
                            ),
                          );
                        }
                        return ListView.separated(
                          shrinkWrap: true,
                          itemCount: lists.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final list = lists[index];
                            return Material(
                              color: palette.surfaceLow,
                              borderRadius: BorderRadius.circular(10),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: list.id == null
                                    ? null
                                    : () async {
                                        await sheetRef
                                            .read(sharedListRepositoryProvider)
                                            .addTitre(
                                              listId: list.id!,
                                              titre: titre,
                                            );
                                        sheetRef
                                            .invalidate(mySharedListsProvider);
                                        sheetRef.invalidate(
                                          sharedListDetailProvider,
                                        );
                                        if (sheetContext.mounted) {
                                          Navigator.of(sheetContext)
                                              .pop(true);
                                        }
                                      },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.playlist_add_rounded,
                                        size: 20,
                                        color: palette.primary,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              list.nom,
                                              style: GoogleFonts.oswald(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: palette.onSurface,
                                              ),
                                            ),
                                            Text(
                                              '${list.itemCount} titre(s) · ${list.isPublic ? 'partagée' : 'privée'}',
                                              style: GoogleFonts.oswald(
                                                fontSize: 11,
                                                color:
                                                    palette.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.add_circle_outline_rounded,
                                        size: 20,
                                        color: palette.primary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  if (result == true && context.mounted) {
    AppSnackBar.show(
      context,
      '« ${titre.nom} » ajouté à la liste partagée.',
    );
  }
}

class ActionRowButton extends StatelessWidget {
  const ActionRowButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: palette.surfaceLow,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Icon(icon, size: 20, color: palette.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.oswald(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: palette.onSurface,
                  ),
                ),
              ),
              trailing ??
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: palette.outline,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showShareListsSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  await showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) {
      return Consumer(
        builder: (context, sheetRef, _) {
          final palette = AppPalette.of(context);
          final listsAsync = sheetRef.watch(mySharedListsProvider);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Partager ma liste',
                    style: GoogleFonts.anton(
                      fontSize: 24,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Une liste partagée est en lecture seule pour les autres. '
                    'Ils peuvent en importer les titres.',
                    style: GoogleFonts.oswald(
                      fontSize: 13,
                      height: 1.45,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ActionRowButton(
                    icon: Icons.add_rounded,
                    label: 'Créer une liste partagée',
                    onTap: () async {
                      final list = await showCreateSharedListDialog(
                        sheetContext,
                        sheetRef,
                      );
                      if (list == null || !sheetContext.mounted) return;
                      Navigator.of(sheetContext).pop();
                      if (list.id != null) {
                        context.push('/liste/${list.id}');
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  ActionRowButton(
                    icon: Icons.folder_shared_outlined,
                    label: 'Voir toutes mes listes',
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      context.push('/listes');
                    },
                  ),
                  const SizedBox(height: 8),
                  listsAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (lists) {
                      if (lists.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          Text(
                            'MES LISTES',
                            style: GoogleFonts.oswald(
                              fontSize: 10.5,
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w600,
                              color: palette.secondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          for (final list in lists.take(4))
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              leading: Icon(
                                Icons.playlist_play_rounded,
                                color: palette.primary,
                              ),
                              title: Text(
                                list.nom,
                                style: GoogleFonts.oswald(
                                  fontSize: 14,
                                  color: palette.onSurface,
                                ),
                              ),
                              subtitle: Text(
                                '${list.itemCount} titre(s)',
                                style: GoogleFonts.oswald(
                                  fontSize: 11,
                                  color: palette.onSurfaceVariant,
                                ),
                              ),
                              trailing: Icon(
                                Icons.chevron_right_rounded,
                                color: palette.outline,
                              ),
                              onTap: () {
                                Navigator.of(sheetContext).pop();
                                if (list.id != null) {
                                  context.push('/liste/${list.id}');
                                }
                              },
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
```

## `lib/widgets/showflix_logo.dart`

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';

class ShowFlixLogo extends StatelessWidget {
  const ShowFlixLogo({super.key, this.fontSize = 26});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'ShowFlix',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'SHOW',
            style: GoogleFonts.anton(
              fontSize: fontSize,
              height: 1,
              letterSpacing: 0.4,
              color: BrandColors.purple,
            ),
          ),
          Text(
            'FLIX',
            style: GoogleFonts.anton(
              fontSize: fontSize,
              height: 1,
              letterSpacing: 0.4,
              color: BrandColors.pink,
            ),
          ),
        ],
      ),
    );
  }
}
```

## `lib/widgets/star_rating.dart`

```dart
import 'package:flutter/material.dart';

import '../core/app_palette.dart';

class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 22,
    this.spacing = 4,
    this.activeColor,
    this.inactiveColor,
  });

  final double? value;
  final ValueChanged<double?>? onChanged;
  final double size;
  final double spacing;
  final Color? activeColor;
  final Color? inactiveColor;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final current = value ?? 0;
    final color = activeColor ?? palette.star;
    final empty = inactiveColor ?? palette.outlineVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 1; index <= 5; index++)
          Padding(
            padding: EdgeInsets.only(right: index == 5 ? 0 : spacing),
            child: onChanged == null
                ? Icon(
                    current >= index - 0.25
                        ? Icons.star_rounded
                        : (current >= index - 0.75
                            ? Icons.star_half_rounded
                            : Icons.star_outline_rounded),
                    size: size,
                    color: current >= index - 0.75 ? color : empty,
                  )
                : InkResponse(
                    onTap: () => onChanged!(index.toDouble()),
                    radius: size * 0.8,
                    child: Icon(
                      current >= index
                          ? Icons.star_rounded
                          : (current >= index - 0.5
                              ? Icons.star_half_rounded
                              : Icons.star_outline_rounded),
                      size: size,
                      color: current >= index - 0.5 ? color : empty,
                    ),
                  ),
          ),
      ],
    );
  }
}

class RatingPill extends StatelessWidget {
  const RatingPill({
    super.key,
    required this.note,
    this.compact = false,
  });

  final double note;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final value = note == note.roundToDouble()
        ? note.toStringAsFixed(0)
        : note.toStringAsFixed(1);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: palette.surfaceLowest.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: palette.shadow,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: compact ? 11 : 13, color: palette.star),
          const SizedBox(width: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: compact ? 10.5 : 12,
              fontWeight: FontWeight.w700,
              color: palette.onSurface,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}
```

## `lib/widgets/stat_card.dart`

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accent,
    this.compact = false,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.oswald(
                    fontSize: compact ? 11.5 : 12.5,
                    fontWeight: FontWeight.w500,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ),
              Icon(icon, size: compact ? 15 : 17, color: accent),
            ],
          ),
          SizedBox(height: compact ? 8 : 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.anton(
              fontSize: compact ? 22 : 27,
              height: 1,
              color: label.toLowerCase().contains('note')
                  ? accent
                  : palette.onSurface,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.oswald(
              fontSize: compact ? 10.5 : 11.5,
              color: palette.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
```

## `lib/widgets/titre_card.dart`

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';
import '../data/models/titre.dart';
import 'poster_image.dart';
import 'star_rating.dart';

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

    Widget poster = PosterImage(
      path: titre.imagePath,
      title: titre.nom,
    );
    if (hero) {
      poster = Hero(tag: tag, child: poster);
    }

    return Semantics(
      button: true,
      label: '${titre.nom}, ${titre.typeLabel}, ${titre.annee}',
      child: Material(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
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
                          child: RatingPill(note: titre.note!, compact: true),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titre.nom,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.anton(
                          fontSize: 17,
                          height: 1.08,
                          letterSpacing: 0.1,
                          color: palette.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        titre.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.oswald(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                          color: palette.onSurfaceVariant,
                        ),
                      ),
                    ],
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
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: palette.surfaceLowest.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: palette.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: palette.shadow,
            blurRadius: 5,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Text(
        label,
        style: GoogleFonts.oswald(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          color: palette.onSurface,
          height: 1.1,
        ),
      ),
    );
  }
}
```

## `test/widget_test.dart`

```dart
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
    expect(formatDuration(120), '2h');
    expect(formatDuration(135), '2h 15m');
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
      const TitreQuery(
        sort: TitreSort.year,
        genres: {'Drame'},
        search: 'bat',
      ),
    );
    expect(filtered.single.nom, 'Batman');
  });
}
```

