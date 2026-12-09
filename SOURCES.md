# ShowFlix - code source complet

Export de `pubspec.yaml`, de tous les fichiers Dart de `lib/` et des tests de `test/`.

## `pubspec.yaml`

```yaml
name: showflix
description: "ShowFlix — votre cinémathèque synchronisée, utilisable hors ligne."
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
  supabase_flutter: ^2.18.4
  connectivity_plus: ^7.3.2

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
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_router.dart';
import 'core/app_theme.dart';
import 'providers/app_providers.dart';
import 'providers/auth_provider.dart';
import 'providers/social_providers.dart';
import 'providers/settings_provider.dart';
import 'providers/titres_provider.dart';

class ShowFlixApp extends ConsumerStatefulWidget {
  const ShowFlixApp({super.key});

  @override
  ConsumerState<ShowFlixApp> createState() => _ShowFlixAppState();
}

class _ShowFlixAppState extends ConsumerState<ShowFlixApp>
    with WidgetsBindingObserver {
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      results,
    ) {
      if (results.any((result) => result != ConnectivityResult.none)) {
        _syncWhenConnected();
      }
    });
  }

  @override
  void dispose() {
    unawaited(_connectivitySubscription?.cancel());
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncWhenConnected();
    }
  }

  void _syncWhenConnected() {
    unawaited(
      _syncCurrentUser().catchError((Object error, StackTrace stackTrace) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'ShowFlix synchronization',
          ),
        );
      }),
    );
  }

  Future<void> _syncCurrentUser() async {
    final userId = ref.read(authProvider)?.id;
    if (userId == null) return;
    await ref.read(friendRepositoryProvider).getFriends(userId);
    await ref.read(supabaseSyncServiceProvider).syncUser(userId);
    ref
      ..invalidate(titresProvider)
      ..invalidate(mySharedListsProvider)
      ..invalidate(sharedWithMeProvider)
      ..invalidate(friendsProvider)
      ..invalidate(friendRequestsProvider);
  }

  @override
  Widget build(BuildContext context) {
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
      supportedLocales: const [Locale('fr', 'FR'), Locale('en')],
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
```

## `lib/core/app_router.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/auth/avatar_picker_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/login_transition_screen.dart';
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
import '../data/models/user_profile.dart';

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
      final isLoginTransition = location == '/connexion';
      if (isLoginTransition && user == null && state.extra is! UserProfile) {
        return '/login';
      }
      final isReturningToSignup =
          location == '/register' &&
          state.uri.queryParameters['returnFromAvatar'] == 'true';
      final isCompletingSignup =
          location == '/register' &&
          ref.read(authProvider.notifier).registrationInProgress;

      if (user == null && !isAuthRoute && !isLoginTransition) return '/login';
      if (user != null &&
          isAuthRoute &&
          !isReturningToSignup &&
          !isCompletingSignup) {
        return '/accueil';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/connexion',
        builder: (context, state) {
          final extraProfile = state.extra;
          final profile = extraProfile is UserProfile
              ? extraProfile
              : ref.read(authProvider);
          return profile == null
              ? const LoginScreen()
              : LoginTransitionScreen(profile: profile);
        },
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => SignupScreen(
          returnFromAvatar:
              state.uri.queryParameters['returnFromAvatar'] == 'true',
        ),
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
  return '${hours}h ${rest.toString().padLeft(2, '0')}m';
}

String formatTotalDuration(int minutes) {
  if (minutes <= 0) return '0m';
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

## `lib/core/supabase_config.dart`

```dart
abstract final class SupabaseConfig {
  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://oulevbspnoktntneaedu.supabase.co',
  );
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_uuS7p6HxrEFVSLpTfv3S8w_qgdCQh5E',
  );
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
  static const schemaVersion = 6;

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
              supabase_user_id TEXT UNIQUE,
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
              remote_id TEXT,
              modified_at TEXT NOT NULL DEFAULT '',
              FOREIGN KEY (user_id) REFERENCES profiles (id) ON DELETE CASCADE
            )
          ''');
          await db.execute('CREATE INDEX idx_titres_user ON titres (user_id)');

          await db.execute('''
            CREATE TABLE shared_lists (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              owner_id INTEGER NOT NULL,
              nom TEXT NOT NULL,
              description TEXT NOT NULL DEFAULT '',
              is_public INTEGER NOT NULL DEFAULT 1,
              created_at TEXT NOT NULL,
              remote_id TEXT,
              share_token TEXT,
              modified_at TEXT NOT NULL DEFAULT '',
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
              remote_id TEXT,
              modified_at TEXT NOT NULL DEFAULT '',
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
              remote_id TEXT,
              status TEXT NOT NULL DEFAULT 'accepted'
                CHECK (status IN ('pending', 'accepted', 'removed')),
              created_at TEXT NOT NULL,
              PRIMARY KEY (user_id, friend_id),
              FOREIGN KEY (user_id) REFERENCES profiles (id) ON DELETE CASCADE,
              FOREIGN KEY (friend_id) REFERENCES profiles (id) ON DELETE CASCADE
            )
          ''');
          await db.execute('''
            CREATE TABLE sync_tombstones (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              entity TEXT NOT NULL,
              remote_id TEXT NOT NULL,
              owner_remote_id TEXT NOT NULL,
              deleted_at TEXT NOT NULL,
              UNIQUE (entity, remote_id)
            )
          ''');
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 3) {
            await db.delete('titres');
            await db.execute('DROP TABLE IF EXISTS sample_seeded_profiles');
          }
          if (oldVersion < 4) {
            await db.execute(
              'ALTER TABLE profiles ADD COLUMN supabase_user_id TEXT',
            );
            await db.execute(
              'CREATE UNIQUE INDEX idx_profiles_supabase_user '
              'ON profiles (supabase_user_id)',
            );
          }
          if (oldVersion < 5) {
            await db.execute(
              "ALTER TABLE friendships ADD COLUMN status TEXT NOT NULL "
              "DEFAULT 'accepted'",
            );
            await db.execute(
              'ALTER TABLE friendships ADD COLUMN remote_id TEXT',
            );
          }
          if (oldVersion < 6) {
            await db.execute('ALTER TABLE titres ADD COLUMN remote_id TEXT');
            await db.execute(
              "ALTER TABLE titres ADD COLUMN modified_at TEXT NOT NULL DEFAULT ''",
            );
            await db.execute(
              'UPDATE titres SET modified_at = date_ajout WHERE modified_at = \'\'',
            );
            await db.execute(
              'ALTER TABLE shared_lists ADD COLUMN remote_id TEXT',
            );
            await db.execute(
              'ALTER TABLE shared_lists ADD COLUMN share_token TEXT',
            );
            await db.execute(
              "ALTER TABLE shared_lists ADD COLUMN modified_at TEXT NOT NULL DEFAULT ''",
            );
            await db.execute(
              'UPDATE shared_lists SET modified_at = created_at WHERE modified_at = \'\'',
            );
            await db.execute(
              'ALTER TABLE shared_list_items ADD COLUMN remote_id TEXT',
            );
            await db.execute(
              "ALTER TABLE shared_list_items ADD COLUMN modified_at TEXT NOT NULL DEFAULT ''",
            );
            await db.execute(
              'UPDATE shared_list_items SET modified_at = added_at WHERE modified_at = \'\'',
            );
            await db.execute('''
              CREATE TABLE sync_tombstones (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                entity TEXT NOT NULL,
                remote_id TEXT NOT NULL,
                owner_remote_id TEXT NOT NULL,
                deleted_at TEXT NOT NULL,
                UNIQUE (entity, remote_id)
              )
            ''');
          }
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
    this.remoteId,
    this.shareToken,
    this.modifiedAt,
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
  final String? remoteId;
  final String? shareToken;
  final DateTime? modifiedAt;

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
    String? remoteId,
    String? shareToken,
    DateTime? modifiedAt,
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
      remoteId: remoteId ?? this.remoteId,
      shareToken: shareToken ?? this.shareToken,
      modifiedAt: modifiedAt ?? this.modifiedAt,
    );
  }

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'owner_id': ownerId,
    'nom': nom,
    'description': description,
    'is_public': isPublic ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
    'remote_id': remoteId,
    'share_token': shareToken,
    'modified_at': (modifiedAt ?? createdAt).toIso8601String(),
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
      remoteId: map['remote_id'] as String?,
      shareToken: map['share_token'] as String?,
      modifiedAt: DateTime.tryParse(map['modified_at'] as String? ?? ''),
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
          DateTime.tryParse(map['added_at'] as String? ?? '') ?? DateTime.now(),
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
    final episodePart = episode == null ? '' : ' · Ép.$episode';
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
      genres:
          (json['genres'] as List?)?.map((e) => e.toString()).toList() ??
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
      dateVisionnage: DateTime.tryParse(
        json['date_visionnage'] as String? ?? '',
      ),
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

/// Profil mis en cache localement, associé à un compte Supabase si disponible.
@immutable
class UserProfile {
  const UserProfile({
    this.id,
    this.supabaseUserId,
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
  final String? supabaseUserId;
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
    String? supabaseUserId,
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
      supabaseUserId: supabaseUserId ?? this.supabaseUserId,
      pseudo: pseudo ?? this.pseudo,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      rememberMe: rememberMe ?? this.rememberMe,
      avatar: avatar == _unset ? this.avatar : avatar as String?,
      bio: bio ?? this.bio,
      isPublic: isPublic ?? this.isPublic,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      autoplayTrailers: autoplayTrailers ?? this.autoplayTrailers,
      darkMode: darkMode ?? this.darkMode,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'supabase_user_id': supabaseUserId,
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
      supabaseUserId: map['supabase_user_id'] as String?,
      pseudo: map['pseudo'] as String? ?? '',
      passwordHash: map['password_hash'] as String? ?? '',
      passwordSalt: map['password_salt'] as String? ?? '',
      rememberMe: (map['remember_me'] as int? ?? 0) == 1,
      avatar: map['avatar'] as String?,
      bio: map['bio'] as String? ?? '',
      isPublic: (map['is_public'] as int? ?? 1) == 1,
      notificationsEnabled: (map['notifications_enabled'] as int? ?? 1) == 1,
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
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../database/app_database.dart';
import '../models/user_profile.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AuthRepository {
  AuthRepository(this._database, [this._supabase]);

  final AppDatabase _database;
  final supabase.SupabaseClient? _supabase;

  Future<List<UserProfile>> getProfiles() async {
    final db = await _database.database;
    final rows = await db.query(
      'profiles',
      where: "password_hash != ''",
      orderBy: 'created_at ASC',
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

    final remoteUserId = await _createRemoteAccount(
      pseudo: cleanPseudo,
      password: password,
    );
    final remoteProfile = profile.copyWith(supabaseUserId: remoteUserId);
    await _upsertRemoteProfile(remoteProfile);
    final db = await _database.database;
    try {
      final id = await db.insert('profiles', remoteProfile.toMap());
      return remoteProfile.copyWith(id: id);
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw const AuthException('Ce pseudonyme est déjà utilisé.');
      }
      throw const AuthException('Impossible de créer le compte. Réessayez.');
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

    final remoteUserId = await _signInOrCreateRemote(
      pseudo: fresh.pseudo,
      password: password,
    );
    final updated = fresh.copyWith(
      rememberMe: rememberMe,
      supabaseUserId: remoteUserId ?? fresh.supabaseUserId,
    );
    await updateProfile(updated);
    if (remoteUserId != null) await _upsertRemoteProfile(updated);
    return updated;
  }

  Future<UserProfile> loginByPseudo({
    required String pseudo,
    required String password,
    required bool rememberMe,
  }) async {
    final cleanPseudo = pseudo.trim();
    if (cleanPseudo.isEmpty || password.isEmpty) {
      throw const AuthException('Saisissez votre pseudonyme et mot de passe.');
    }

    final client = _supabase;
    if (client == null) {
      throw const AuthException(
        'La connexion multi-appareils n’est pas configurée.',
      );
    }

    late final supabase.AuthResponse response;
    try {
      response = await _signInRemote(pseudo: cleanPseudo, password: password);
    } on supabase.AuthRetryableFetchException {
      throw const AuthException(
        'Connexion Internet requise pour ce compte sur cet appareil.',
      );
    } on supabase.AuthApiException catch (error) {
      if (_isInvalidCredentials(error)) {
        throw const AuthException('Pseudonyme ou mot de passe incorrect.');
      }
      throw AuthException('Connexion Supabase impossible : ${error.message}');
    }
    final user = response.user;
    if (user == null) {
      throw const AuthException('Compte Supabase introuvable.');
    }

    final db = await _database.database;
    final localRows = await db.query(
      'profiles',
      where: 'supabase_user_id = ?',
      whereArgs: [user.id],
      limit: 1,
    );
    if (localRows.isNotEmpty) {
      final local = UserProfile.fromMap(localRows.first);
      final updated = local.copyWith(rememberMe: rememberMe);
      await updateProfile(updated);
      await _upsertRemoteProfile(updated);
      return updated;
    }

    final legacyRows = await db.query(
      'profiles',
      where: 'pseudo = ? COLLATE NOCASE',
      whereArgs: [cleanPseudo],
      limit: 1,
    );
    if (legacyRows.isNotEmpty) {
      final legacy = UserProfile.fromMap(legacyRows.first);
      if (!await verifyPassword(legacy, password)) {
        throw const AuthException(
          'Un profil local porte ce pseudonyme avec un autre mot de passe.',
        );
      }
      final linked = legacy.copyWith(
        supabaseUserId: user.id,
        rememberMe: rememberMe,
      );
      await updateProfile(linked);
      await _upsertRemoteProfile(linked);
      return linked;
    }

    final remoteRows = await client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
    if (remoteRows == null) {
      await client.from('profiles').insert({
        'id': user.id,
        'pseudo': cleanPseudo,
      });
    }

    final profileRow = remoteRows;
    final salt = _generateSalt();
    final profile = UserProfile(
      supabaseUserId: user.id,
      pseudo: profileRow?['pseudo'] as String? ?? cleanPseudo,
      passwordHash: _hashPassword(password, salt),
      passwordSalt: salt,
      rememberMe: rememberMe,
      avatar: profileRow?['avatar'] as String?,
      bio: profileRow?['bio'] as String? ?? '',
      isPublic: profileRow?['is_public'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(profileRow?['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
    final id = await db.insert('profiles', profile.toMap());
    return profile.copyWith(id: id);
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
    final cleanPseudo = pseudo.trim();
    final remoteId = profile.supabaseUserId;
    if (_supabase != null && remoteId != null) {
      await _supabase
          .from('profiles')
          .update({'pseudo': cleanPseudo})
          .eq('id', remoteId);
      try {
        await _supabase.auth.updateUser(
          supabase.UserAttributes(email: _loginEmail(cleanPseudo)),
        );
      } on supabase.AuthException {
        await _supabase
            .from('profiles')
            .update({'pseudo': profile.pseudo})
            .eq('id', remoteId);
        rethrow;
      }
    }
    await updateProfile(profile.copyWith(pseudo: cleanPseudo));
  }

  Future<bool> verifyPassword(UserProfile profile, String password) async {
    final hash = _hashPassword(password, profile.passwordSalt);
    return _constantTimeEquals(hash, profile.passwordHash);
  }

  Future<void> deleteProfile(int id) async {
    final db = await _database.database;
    await db.delete('profiles', where: 'id = ?', whereArgs: [id]);
  }

  Future<String> _createRemoteAccount({
    required String pseudo,
    required String password,
  }) async {
    final client = _supabase;
    if (client == null) {
      throw const AuthException(
        'Une connexion Internet est requise pour créer un compte.',
      );
    }

    try {
      final response = await client.auth.signUp(
        email: _loginEmail(pseudo),
        password: password,
      );
      final user = response.user;
      if (user == null || response.session == null) {
        throw const AuthException(
          'La création distante a réussi sans session. Vérifiez que '
          '« Confirm email » est désactivé dans Supabase.',
        );
      }
      return user.id;
    } on supabase.AuthRetryableFetchException {
      throw const AuthException(
        'Connexion Internet requise : le compte n’a pas été créé. '
        'Vérifiez votre réseau puis réessayez.',
      );
    } on supabase.AuthApiException catch (error) {
      if (_isDuplicateAccount(error)) {
        throw const AuthException('Ce pseudonyme est déjà utilisé en ligne.');
      }
      throw AuthException('Inscription Supabase impossible : ${error.message}');
    }
  }

  Future<String?> _signInOrCreateRemote({
    required String pseudo,
    required String password,
  }) async {
    final client = _supabase;
    if (client == null) return null;

    try {
      final response = await _signInRemote(pseudo: pseudo, password: password);
      return response.user?.id;
    } on supabase.AuthRetryableFetchException {
      return null;
    } on supabase.AuthApiException catch (error) {
      if (!_isInvalidCredentials(error)) {
        throw AuthException('Connexion Supabase impossible : ${error.message}');
      }
    }

    try {
      final response = await client.auth.signUp(
        email: _loginEmail(pseudo),
        password: password,
      );
      final user = response.user;
      if (user == null || response.session == null) {
        throw const AuthException(
          'La création distante a réussi sans session. Vérifiez que '
          '« Confirm email » est désactivé dans Supabase.',
        );
      }
      return user.id;
    } on supabase.AuthRetryableFetchException {
      return null;
    } on supabase.AuthApiException catch (error) {
      if (_isDuplicateAccount(error)) {
        throw const AuthException(
          'Le mot de passe de ce compte ne correspond pas au compte en ligne.',
        );
      }
      throw AuthException('Connexion Supabase impossible : ${error.message}');
    }
  }

  Future<supabase.AuthResponse> _signInRemote({
    required String pseudo,
    required String password,
  }) async {
    final client = _supabase;
    if (client == null) {
      throw const AuthException('La connexion Supabase n’est pas configurée.');
    }
    return client.auth.signInWithPassword(
      email: _loginEmail(pseudo),
      password: password,
    );
  }

  Future<void> _upsertRemoteProfile(UserProfile profile) async {
    final client = _supabase;
    final remoteId = profile.supabaseUserId;
    if (client == null || remoteId == null) return;

    await client.from('profiles').upsert({
      'id': remoteId,
      'pseudo': profile.pseudo,
      'avatar': profile.avatar,
      'bio': profile.bio,
      'is_public': profile.isPublic,
      'created_at': profile.createdAt.toUtc().toIso8601String(),
    });
  }

  String _loginEmail(String pseudo) {
    final normalized = pseudo.trim().toLowerCase();
    final encoded = base64Url
        .encode(utf8.encode(normalized))
        .replaceAll('=', '');
    return 'u$encoded@users.showflix.invalid';
  }

  bool _isInvalidCredentials(supabase.AuthApiException error) {
    return error.message.toLowerCase().contains('invalid login credentials');
  }

  bool _isDuplicateAccount(supabase.AuthApiException error) {
    final message = error.message.toLowerCase();
    return message.contains('already registered') ||
        message.contains('already exists') ||
        message.contains('user already');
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
import 'package:http/http.dart' show ClientException;
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../database/app_database.dart';
import '../models/user_profile.dart';

class FriendRepository {
  FriendRepository(this._database, [this._supabase]);

  final AppDatabase _database;
  final supabase.SupabaseClient? _supabase;

  Future<List<UserProfile>> getFriends(int userId) async {
    await _syncRemote(userId);
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''SELECT p.* FROM profiles p
         INNER JOIN friendships f ON f.friend_id = p.id
         WHERE f.user_id = ? AND f.status = 'accepted'
         ORDER BY p.pseudo COLLATE NOCASE ASC''',
      [userId],
    );
    return rows.map(UserProfile.fromMap).toList();
  }

  Future<List<UserProfile>> getFriendRequests(int userId) async {
    await _syncRemote(userId);
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''SELECT p.* FROM profiles p
         INNER JOIN friendships f ON f.user_id = p.id
         WHERE f.friend_id = ? AND f.status = 'pending'
         ORDER BY f.created_at DESC''',
      [userId],
    );
    return rows.map(UserProfile.fromMap).toList();
  }

  Future<List<UserProfile>> getSuggestions(int userId) async {
    await _syncRemote(userId);
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''SELECT * FROM profiles
         WHERE id != ?
           AND id NOT IN (
             SELECT CASE WHEN user_id = ? THEN friend_id ELSE user_id END
             FROM friendships
             WHERE (user_id = ? OR friend_id = ?)
               AND status IN ('pending', 'accepted')
           )
         ORDER BY pseudo COLLATE NOCASE ASC''',
      [userId, userId, userId, userId],
    );
    return rows.map(UserProfile.fromMap).toList();
  }

  Future<List<UserProfile>> searchByPseudo(int userId, String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.length < 2) return const [];
    final client = _supabase;
    if (client == null) {
      throw StateError('La recherche d’amis nécessite une connexion Internet.');
    }
    final current = await getProfile(userId);
    final currentRemoteId = current?.supabaseUserId;
    if (currentRemoteId == null ||
        client.auth.currentUser?.id != currentRemoteId) {
      throw StateError(
        'Connectez-vous à votre compte en ligne pour rechercher des amis.',
      );
    }

    final result = await client.rpc(
      'search_profiles_by_pseudo',
      params: {'p_query': cleanQuery},
    );
    final profiles = <UserProfile>[];
    for (final value in result as List) {
      final row = Map<String, dynamic>.from(value as Map);
      final profile = await _cacheRemoteProfile(row);
      if (profile.id == null || profile.id == userId) continue;
      if (await relationshipStatus(userId, profile.id!) != null) continue;
      profiles.add(profile);
    }
    return profiles;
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
      where: 'user_id = ? AND friend_id = ? AND status = ?',
      whereArgs: [userId, friendId, 'accepted'],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<String?> relationshipStatus(int userId, int friendId) async {
    final db = await _database.database;
    final rows = await db.query(
      'friendships',
      where:
          '((user_id = ? AND friend_id = ?) OR '
          '(user_id = ? AND friend_id = ?)) AND status != ?',
      whereArgs: [userId, friendId, friendId, userId, 'removed'],
    );
    if (rows.any((row) => row['status'] == 'accepted')) return 'accepted';
    for (final row in rows) {
      if (row['status'] != 'pending') continue;
      return row['user_id'] == userId ? 'outgoing' : 'incoming';
    }
    return null;
  }

  Future<void> addFriend(int userId, int friendId) async {
    if (userId == friendId) return;
    final db = await _database.database;
    final existing = await db.query(
      'friendships',
      where: 'user_id = ? AND friend_id = ?',
      whereArgs: [userId, friendId],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      final status = existing.first['status'] as String?;
      if (status == 'pending' || status == 'accepted') return;
      await db.update(
        'friendships',
        {
          'status': 'pending',
          'remote_id': null,
          'created_at': DateTime.now().toIso8601String(),
        },
        where: 'user_id = ? AND friend_id = ?',
        whereArgs: [userId, friendId],
      );
      await _syncRemote(userId);
      return;
    }
    await db.insert('friendships', {
      'user_id': userId,
      'friend_id': friendId,
      'status': 'pending',
      'created_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    await _syncRemote(userId);
  }

  Future<void> acceptFriendRequest(int userId, int requesterId) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      final request = await txn.query(
        'friendships',
        where: 'user_id = ? AND friend_id = ? AND status = ?',
        whereArgs: [requesterId, userId, 'pending'],
        limit: 1,
      );
      if (request.isEmpty) return;
      final row = request.first;
      await txn.update(
        'friendships',
        {'status': 'accepted'},
        where: 'user_id = ? AND friend_id = ?',
        whereArgs: [requesterId, userId],
      );
      await txn.insert('friendships', {
        'user_id': userId,
        'friend_id': requesterId,
        'remote_id': row['remote_id'],
        'status': 'accepted',
        'created_at': row['created_at'],
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
    await _syncRemote(userId);
  }

  Future<void> declineFriendRequest(int userId, int requesterId) async {
    final db = await _database.database;
    await db.update(
      'friendships',
      {'status': 'removed'},
      where: 'user_id = ? AND friend_id = ? AND status = ?',
      whereArgs: [requesterId, userId, 'pending'],
    );
    await _syncRemote(userId);
  }

  Future<void> removeFriend(int userId, int friendId) async {
    final db = await _database.database;
    await db.update(
      'friendships',
      {'status': 'removed'},
      where:
          '(user_id = ? AND friend_id = ?) OR (user_id = ? AND friend_id = ?)',
      whereArgs: [userId, friendId, friendId, userId],
    );
    await _syncRemote(userId);
  }

  Future<int> friendCount(int userId) async {
    final db = await _database.database;
    final result = await db.rawQuery(
      '''SELECT COUNT(*) AS total FROM friendships
         WHERE user_id = ? AND status = 'accepted' ''',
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

  Future<void> _syncRemote(int userId) async {
    final client = _supabase;
    if (client == null) return;
    final db = await _database.database;
    final current = await getProfile(userId);
    final remoteId = current?.supabaseUserId;
    if (remoteId == null) return;

    try {
      final legacyAccepted = await db.query(
        'friendships',
        where: 'user_id = ? AND status = ? AND remote_id IS NULL',
        whereArgs: [userId, 'accepted'],
      );
      for (final relation in legacyAccepted) {
        final friendId = relation['friend_id'] as int;
        final friend = await getProfile(friendId);
        if (friend?.supabaseUserId == null) continue;
        await db.update(
          'friendships',
          {'status': 'pending'},
          where:
              '(user_id = ? AND friend_id = ?) OR '
              '(user_id = ? AND friend_id = ?)',
          whereArgs: [userId, friendId, friendId, userId],
        );
      }

      final pending = await db.query(
        'friendships',
        where: 'user_id = ? AND status = ?',
        whereArgs: [userId, 'pending'],
      );
      for (final relation in pending) {
        final friend = await getProfile(relation['friend_id'] as int);
        final friendRemoteId = friend?.supabaseUserId;
        if (friendRemoteId == null) continue;
        var relationId = relation['remote_id'] as String?;
        if (relationId == null) {
          final existing = await client
              .from('friendships')
              .select('id')
              .eq('requester_id', remoteId)
              .eq('recipient_id', friendRemoteId)
              .maybeSingle();
          if (existing != null) {
            relationId = existing['id'] as String;
          } else {
            final created = await client
                .from('friendships')
                .insert({
                  'requester_id': remoteId,
                  'recipient_id': friendRemoteId,
                  'status': 'pending',
                })
                .select('id')
                .single();
            relationId = created['id'] as String;
          }
          await db.update(
            'friendships',
            {'remote_id': relationId},
            where: 'user_id = ? AND friend_id = ?',
            whereArgs: [userId, relation['friend_id']],
          );
        }
      }

      final acceptedRequests = await db.query(
        'friendships',
        where:
            'user_id != ? AND friend_id = ? '
            'AND status = ? AND remote_id IS NOT NULL',
        whereArgs: [userId, userId, 'accepted'],
      );
      for (final relation in acceptedRequests) {
        await client
            .from('friendships')
            .update({'status': 'accepted'})
            .eq('id', relation['remote_id'] as String)
            .eq('recipient_id', remoteId)
            .eq('status', 'pending');
      }

      final removed = await db.query(
        'friendships',
        where:
            'status = ? AND remote_id IS NOT NULL '
            'AND (user_id = ? OR friend_id = ?)',
        whereArgs: ['removed', userId, userId],
      );
      final removedIds = removed
          .map((row) => row['remote_id'] as String)
          .toSet();
      for (final id in removedIds) {
        await client.from('friendships').delete().eq('id', id);
      }

      final outgoing = await client
          .from('friendships')
          .select()
          .eq('requester_id', remoteId);
      final incoming = await client
          .from('friendships')
          .select()
          .eq('recipient_id', remoteId);
      final remoteRows = <String, Map<String, dynamic>>{
        for (final row in outgoing) row['id'] as String: row,
        for (final row in incoming) row['id'] as String: row,
      };
      final localCloudRows = await db.query(
        'friendships',
        where:
            'remote_id IS NOT NULL AND (user_id = ? OR friend_id = ?) '
            'AND status IN (?, ?)',
        whereArgs: [userId, userId, 'pending', 'accepted'],
      );
      final remoteIds = remoteRows.keys.toSet();
      for (final relation in localCloudRows) {
        final relationId = relation['remote_id'] as String;
        if (!remoteIds.contains(relationId)) {
          await db.update(
            'friendships',
            {'status': 'removed'},
            where: 'remote_id = ?',
            whereArgs: [relationId],
          );
        }
      }

      for (final row in remoteRows.values) {
        final requester = row['requester_id'] as String;
        final recipient = row['recipient_id'] as String;
        final otherRemoteId = requester == remoteId ? recipient : requester;
        final friend = await _findOrCreateRemoteProfile(otherRemoteId);
        if (friend?.id == null) continue;
        final fromId = requester == remoteId ? userId : friend!.id!;
        final toId = requester == remoteId ? friend!.id! : userId;
        if (row['status'] == 'accepted') {
          await _insertLocalRelation(
            db,
            fromId,
            toId,
            row['id'] as String,
            'accepted',
            row['created_at'] as String,
          );
          await _insertLocalRelation(
            db,
            toId,
            fromId,
            row['id'] as String,
            'accepted',
            row['created_at'] as String,
          );
        } else {
          await _insertLocalRelation(
            db,
            fromId,
            toId,
            row['id'] as String,
            'pending',
            row['created_at'] as String,
          );
        }
      }
    } on supabase.AuthRetryableFetchException {
      return;
    } on ClientException {
      return;
    }
  }

  Future<void> _insertLocalRelation(
    Database db,
    int fromId,
    int toId,
    String remoteId,
    String status,
    String createdAt,
  ) async {
    await db.insert('friendships', {
      'user_id': fromId,
      'friend_id': toId,
      'remote_id': remoteId,
      'status': status,
      'created_at': createdAt,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<UserProfile?> _findOrCreateRemoteProfile(String remoteId) async {
    final db = await _database.database;
    final row = await _supabase!
        .from('profiles')
        .select()
        .eq('id', remoteId)
        .maybeSingle();
    if (row == null) return null;
    final local = await db.query(
      'profiles',
      where: 'supabase_user_id = ?',
      whereArgs: [remoteId],
      limit: 1,
    );
    if (local.isNotEmpty) {
      return _updateCachedRemoteProfile(db, local.first, row);
    }
    return _cacheRemoteProfile(row);
  }

  Future<UserProfile> _cacheRemoteProfile(Map<String, dynamic> row) async {
    final db = await _database.database;
    final remoteId = row['id'] as String;
    final local = await db.query(
      'profiles',
      where: 'supabase_user_id = ?',
      whereArgs: [remoteId],
      limit: 1,
    );
    if (local.isNotEmpty) {
      return _updateCachedRemoteProfile(db, local.first, row);
    }

    final profile = UserProfile(
      supabaseUserId: remoteId,
      pseudo: row['pseudo'] as String,
      passwordHash: '',
      passwordSalt: '',
      avatar: row['avatar'] as String?,
      bio: row['bio'] as String? ?? '',
      isPublic: row['is_public'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(row['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
    int id;
    try {
      id = await db.insert('profiles', profile.toMap());
    } on DatabaseException catch (error) {
      if (!error.isUniqueConstraintError()) rethrow;
      final matchingPseudo = await db.query(
        'profiles',
        where: 'pseudo = ? COLLATE NOCASE',
        whereArgs: [profile.pseudo],
        limit: 1,
      );
      if (matchingPseudo.isEmpty) rethrow;
      id = matchingPseudo.first['id'] as int;
      await db.update(
        'profiles',
        {'supabase_user_id': remoteId},
        where: 'id = ?',
        whereArgs: [id],
      );
      final linked = await db.query(
        'profiles',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      return _updateCachedRemoteProfile(db, linked.first, row);
    }
    return profile.copyWith(id: id);
  }

  Future<UserProfile> _updateCachedRemoteProfile(
    Database db,
    Map<String, Object?> localRow,
    Map<String, dynamic> remoteRow,
  ) async {
    final existing = UserProfile.fromMap(localRow);
    final updates = <String, Object?>{};
    if (remoteRow.containsKey('pseudo')) {
      updates['pseudo'] = remoteRow['pseudo'];
    }
    if (remoteRow.containsKey('avatar')) {
      updates['avatar'] = remoteRow['avatar'];
    }
    if (remoteRow.containsKey('bio')) {
      updates['bio'] = remoteRow['bio'] ?? '';
    }
    if (remoteRow.containsKey('is_public')) {
      updates['is_public'] = remoteRow['is_public'] == true ? 1 : 0;
    }
    if (remoteRow.containsKey('created_at')) {
      updates['created_at'] = remoteRow['created_at'];
    }
    if (updates.isNotEmpty && existing.id != null) {
      await db.update(
        'profiles',
        updates,
        where: 'id = ?',
        whereArgs: [existing.id],
      );
    }
    return UserProfile.fromMap({...localRow, ...updates});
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
import '../../services/supabase_sync_service.dart';
import 'titre_repository.dart';

class SharedListRepository {
  SharedListRepository(this._database, this._titres, [this._syncService]);

  final AppDatabase _database;
  final TitreRepository _titres;
  final SupabaseSyncService? _syncService;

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
      modifiedAt: DateTime.now(),
    );
    final id = await db.insert('shared_lists', list.toMap());
    await _syncService?.syncUser(ownerId);
    return list.copyWith(id: id);
  }

  Future<void> update(SharedList list) async {
    if (list.id == null) return;
    final db = await _database.database;
    final values = list.toMap()
      ..remove('id')
      ..['modified_at'] = DateTime.now().toUtc().toIso8601String();
    await db.update(
      'shared_lists',
      values,
      where: 'id = ? AND owner_id = ?',
      whereArgs: [list.id, list.ownerId],
    );
    await _syncService?.syncUser(list.ownerId);
  }

  Future<void> delete(int id, int ownerId) async {
    final db = await _database.database;
    final lists = await db.query(
      'shared_lists',
      columns: ['remote_id'],
      where: 'id = ? AND owner_id = ?',
      whereArgs: [id, ownerId],
      limit: 1,
    );
    if (lists.isEmpty) return;
    final items = await db.query(
      'shared_list_items',
      columns: ['remote_id'],
      where: 'list_id = ?',
      whereArgs: [id],
    );
    for (final item in items) {
      await _syncService?.recordTombstone(
        entity: 'shared_list_items',
        remoteId: item['remote_id'] as String?,
        ownerLocalId: ownerId,
      );
    }
    await _syncService?.recordTombstone(
      entity: 'shared_lists',
      remoteId: lists.first['remote_id'] as String?,
      ownerLocalId: ownerId,
    );
    await db.delete(
      'shared_lists',
      where: 'id = ? AND owner_id = ?',
      whereArgs: [id, ownerId],
    );
    await _syncService?.syncUser(ownerId);
  }

  Future<SharedListDetail?> getDetail({
    required int listId,
    required int viewerId,
  }) async {
    final db = await _database.database;
    final rows = await db.rawQuery('$_selectBase WHERE l.id = ? LIMIT 1', [
      listId,
    ]);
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

  Future<void> addTitre({required int listId, required Titre titre}) async {
    final db = await _database.database;
    final addedAt = DateTime.now().toUtc().toIso8601String();
    await db.insert('shared_list_items', {
      'list_id': listId,
      'data': jsonEncode(titre.toJson()),
      'added_at': addedAt,
      'modified_at': addedAt,
    });
    final lists = await db.query(
      'shared_lists',
      columns: ['owner_id'],
      where: 'id = ?',
      whereArgs: [listId],
      limit: 1,
    );
    if (lists.isNotEmpty) {
      await _syncService?.syncUser(lists.first['owner_id'] as int);
    }
  }

  Future<void> removeItem(int itemId) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''SELECT i.remote_id, l.owner_id FROM shared_list_items i
         INNER JOIN shared_lists l ON l.id = i.list_id
         WHERE i.id = ? LIMIT 1''',
      [itemId],
    );
    if (rows.isEmpty) return;
    final ownerId = rows.first['owner_id'] as int;
    await _syncService?.recordTombstone(
      entity: 'shared_list_items',
      remoteId: rows.first['remote_id'] as String?,
      ownerLocalId: ownerId,
    );
    await db.delete('shared_list_items', where: 'id = ?', whereArgs: [itemId]);
    await _syncService?.syncUser(ownerId);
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
import '../../services/supabase_sync_service.dart';

class TitreRepository {
  TitreRepository(this._database, [this._syncService]);

  final AppDatabase _database;
  final SupabaseSyncService? _syncService;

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
    final values = titre.toMap()
      ..['modified_at'] = DateTime.now().toUtc().toIso8601String();
    final id = await db.insert('titres', values);
    await _syncService?.syncUser(titre.userId);
    return titre.copyWith(id: id);
  }

  Future<void> update(Titre titre) async {
    if (titre.id == null) return;
    final db = await _database.database;
    final values = titre.toMap()
      ..remove('id')
      ..['modified_at'] = DateTime.now().toUtc().toIso8601String();
    await db.update(
      'titres',
      values,
      where: 'id = ? AND user_id = ?',
      whereArgs: [titre.id, titre.userId],
    );
    await _syncService?.syncUser(titre.userId);
  }

  Future<void> delete(int id, int userId) async {
    final db = await _database.database;
    final rows = await db.query(
      'titres',
      columns: ['remote_id'],
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
      limit: 1,
    );
    if (rows.isEmpty) return;
    await _syncService?.recordTombstone(
      entity: 'titles',
      remoteId: rows.first['remote_id'] as String?,
      ownerLocalId: userId,
    );
    await db.delete(
      'titres',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
    await _syncService?.syncUser(userId);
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
    return rows.any(
      (row) => normalizeText(row['nom'] as String? ?? '') == normalized,
    );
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
    final values = imported.toMap()
      ..['modified_at'] = DateTime.now().toUtc().toIso8601String();
    await db.insert('titres', values);
    await _syncService?.syncUser(userId);
    return true;
  }

  Future<void> deleteAllForUser(int userId) async {
    final db = await _database.database;
    final rows = await db.query(
      'titres',
      columns: ['remote_id'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    for (final row in rows) {
      await _syncService?.recordTombstone(
        entity: 'titles',
        remoteId: row['remote_id'] as String?,
        ownerLocalId: userId,
      );
    }
    await db.delete('titres', where: 'user_id = ?', whereArgs: [userId]);
    await _syncService?.syncUser(userId);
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
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/supabase_config.dart';
import 'providers/app_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final preferences = await SharedPreferences.getInstance();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        supabaseClientProvider.overrideWithValue(Supabase.instance.client),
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
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/database/app_database.dart';
import '../data/models/user_profile.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/friend_repository.dart';
import '../data/repositories/shared_list_repository.dart';
import '../data/repositories/titre_repository.dart';
import '../services/image_storage_service.dart';
import '../services/supabase_sync_service.dart';
import '../services/tmdb_service.dart';

/// Remplacé dans `main()` par l'instance réellement chargée.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden');
});

final databaseProvider = Provider<AppDatabase>((ref) => AppDatabase.instance);

final supabaseClientProvider = Provider<SupabaseClient?>((ref) => null);

final supabaseSyncServiceProvider = Provider<SupabaseSyncService>((ref) {
  return SupabaseSyncService(
    ref.watch(databaseProvider),
    ref.watch(supabaseClientProvider),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(databaseProvider),
    ref.watch(supabaseClientProvider),
  );
});

final titreRepositoryProvider = Provider<TitreRepository>((ref) {
  return TitreRepository(
    ref.watch(databaseProvider),
    ref.watch(supabaseSyncServiceProvider),
  );
});

final sharedListRepositoryProvider = Provider<SharedListRepository>((ref) {
  return SharedListRepository(
    ref.watch(databaseProvider),
    ref.watch(titreRepositoryProvider),
    ref.watch(supabaseSyncServiceProvider),
  );
});

final friendRepositoryProvider = Provider<FriendRepository>((ref) {
  return FriendRepository(
    ref.watch(databaseProvider),
    ref.watch(supabaseClientProvider),
  );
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
  bool _registrationInProgress = false;

  @override
  UserProfile? build() => null;

  bool get registrationInProgress => _registrationInProgress;

  void finishRegistrationFlow() {
    _registrationInProgress = false;
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<UserProfile> register({
    required String pseudo,
    required String password,
    required bool rememberMe,
    required bool darkMode,
  }) async {
    _registrationInProgress = true;
    try {
      final profile = await _repository.register(
        pseudo: pseudo,
        password: password,
        rememberMe: rememberMe,
        darkMode: darkMode,
      );
      state = profile;
      ref.invalidate(profilesProvider);
      return profile;
    } catch (_) {
      _registrationInProgress = false;
      rethrow;
    }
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

  Future<UserProfile> loginByPseudo({
    required String pseudo,
    required String password,
    required bool rememberMe,
  }) async {
    final authenticated = await _repository.loginByPseudo(
      pseudo: pseudo,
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

final sharedListDetailProvider = FutureProvider.family<SharedListDetail?, int>((
  ref,
  listId,
) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return null;
  return ref
      .read(sharedListRepositoryProvider)
      .getDetail(listId: listId, viewerId: user!.id!);
});

final publicListsByOwnerProvider = FutureProvider.family<List<SharedList>, int>(
  (ref, ownerId) {
    return ref
        .read(sharedListRepositoryProvider)
        .getPublicListsByOwner(ownerId);
  },
);

final friendsProvider = FutureProvider<List<UserProfile>>((ref) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return const [];
  return ref.read(friendRepositoryProvider).getFriends(user!.id!);
});

final friendRequestsProvider = FutureProvider<List<UserProfile>>((ref) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return const [];
  return ref.read(friendRepositoryProvider).getFriendRequests(user!.id!);
});

final friendSuggestionsProvider = FutureProvider<List<UserProfile>>((ref) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return const [];
  return ref.read(friendRepositoryProvider).getSuggestions(user!.id!);
});

final friendSearchResultsProvider =
    FutureProvider.family<List<UserProfile>, String>((ref, query) {
      final user = ref.watch(authProvider);
      if (user?.id == null || query.trim().length < 2) {
        return const [];
      }
      return ref
          .read(friendRepositoryProvider)
          .searchByPseudo(user!.id!, query);
    });

final friendsCountProvider = FutureProvider<int>((ref) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return 0;
  return ref.read(friendRepositoryProvider).friendCount(user!.id!);
});

final friendSharedTitlesCountProvider = FutureProvider.family<int, int>((
  ref,
  friendId,
) {
  return ref.read(friendRepositoryProvider).sharedTitlesCount(friendId);
});

@immutable
class FriendProfileData {
  const FriendProfileData({
    required this.profile,
    required this.titles,
    required this.sharedLists,
    required this.isFriend,
    required this.friendshipStatus,
    required this.sharedTitlesCount,
  });

  final UserProfile profile;
  final List<Titre> titles;
  final List<SharedList> sharedLists;
  final bool isFriend;
  final String? friendshipStatus;
  final int sharedTitlesCount;
}

final friendProfileProvider = FutureProvider.family<FriendProfileData?, int>((
  ref,
  friendId,
) async {
  final current = ref.watch(authProvider);
  if (current?.id == null) return null;

  final friendRepo = ref.read(friendRepositoryProvider);
  final profile = await friendRepo.getProfile(friendId);
  if (profile == null) return null;

  final isFriend = await friendRepo.areFriends(current!.id!, friendId);
  final friendshipStatus = await friendRepo.relationshipStatus(
    current.id!,
    friendId,
  );
  final titles = profile.isPublic
      ? await ref.read(titreRepositoryProvider).getAll(friendId)
      : const <Titre>[];
  final lists = await ref
      .read(sharedListRepositoryProvider)
      .getPublicListsByOwner(friendId);
  final sharedTitles = await friendRepo.sharedTitlesCount(friendId);

  return FriendProfileData(
    profile: profile,
    titles: titles,
    sharedLists: lists,
    isFriend: isFriend,
    friendshipStatus: friendshipStatus,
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
import '../../widgets/app_snackbar.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/showflix_logo.dart';

const _presetAvatars = <({String asset, String label})>[
  (asset: 'assets/avatars/avatar_4.png', label: 'Avatar Néon Violet'),
  (asset: 'assets/avatars/avatar_5.png', label: 'Avatar Musique & Ciné'),
  (asset: 'assets/avatars/cat.png', label: 'Avatar Chat Cinéphile'),
  (asset: 'assets/avatars/avatar_3.png', label: 'Avatar Astronaute'),
  (asset: 'assets/avatars/avatar_1.png', label: 'Avatar Réalisateur'),
  (asset: 'assets/avatars/avatar_6.png', label: 'Avatar Robot Popcorn'),
];

class AvatarPickerScreen extends ConsumerStatefulWidget {
  const AvatarPickerScreen({super.key, this.source = 'signup'});

  final String source;

  @override
  ConsumerState<AvatarPickerScreen> createState() => _AvatarPickerScreenState();
}

class _AvatarPickerScreenState extends ConsumerState<AvatarPickerScreen> {
  String? _selected;
  String? _hoveredAvatar;
  bool _saving = false;
  bool _initialized = false;

  bool get _isSignup => widget.source == 'signup';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _selected = ref.read(authProvider)?.avatar ?? _presetAvatars.first.asset;
      _initialized = true;
    }
  }

  Future<void> _importPhoto() async {
    try {
      final path = await ref
          .read(imageStorageProvider)
          .pickImage(folder: 'avatars');
      if (path == null || !mounted) return;
      setState(() {
        _selected = path;
        _hoveredAvatar = null;
      });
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
        await ref
            .read(authProvider.notifier)
            .updateCurrentProfile(avatar: _selected);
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

  Future<void> _backToRegistration() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(authProvider.notifier)
          .updateCurrentProfile(avatar: _selected);
      if (!mounted) return;
      context.go('/register?returnFromAvatar=true');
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: palette.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, palette),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 48),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          children: [
                            Text(
                              'Choisissez votre avatar',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.anton(
                                fontSize: 28,
                                height: 36 / 28,
                                color: palette.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Sélectionnez une photo de profil avant d’accéder à votre liste.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.oswald(
                                fontSize: 14,
                                height: 20 / 14,
                                color: palette.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Column(
                          children: [
                            _buildPreview(palette, previewText),
                            const SizedBox(height: 12),
                            _buildImportButton(context, palette),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Semantics(
                          container: true,
                          label: 'Galerie d’avatars',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Avatars Ciné & Séries',
                                style: GoogleFonts.oswald(
                                  fontSize: 12,
                                  height: 16 / 12,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? palette.secondary
                                      : palette.primary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _presetAvatars.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                    ),
                                itemBuilder: (context, index) {
                                  final avatar = _presetAvatars[index];
                                  return _buildAvatarOption(
                                    avatar,
                                    palette,
                                    previewText,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _saving ? null : () => _save(),
                              style: ButtonStyle(
                                minimumSize: const WidgetStatePropertyAll(
                                  Size(0, 48),
                                ),
                                padding: const WidgetStatePropertyAll(
                                  EdgeInsets.symmetric(horizontal: 24),
                                ),
                                elevation: const WidgetStatePropertyAll(0),
                                shape: const WidgetStatePropertyAll(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(3),
                                    ),
                                  ),
                                ),
                                backgroundColor:
                                    WidgetStateProperty.resolveWith((states) {
                                      final active =
                                          states.contains(
                                            WidgetState.pressed,
                                          ) ||
                                          states.contains(WidgetState.hovered);
                                      if (active) {
                                        return isDark
                                            ? palette.primary
                                            : palette.primaryContainer;
                                      }
                                      return isDark
                                          ? palette.primaryContainer
                                          : palette.primary;
                                    }),
                                foregroundColor:
                                    WidgetStateProperty.resolveWith((states) {
                                      final active =
                                          states.contains(
                                            WidgetState.pressed,
                                          ) ||
                                          states.contains(WidgetState.hovered);
                                      if (active) {
                                        return isDark
                                            ? palette.onPrimary
                                            : palette.onPrimaryContainer;
                                      }
                                      return isDark
                                          ? palette.onPrimaryContainer
                                          : palette.onPrimary;
                                    }),
                                textStyle: WidgetStatePropertyAll(
                                  GoogleFonts.oswald(
                                    fontSize: 16,
                                    height: 20 / 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              child: _saving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            _isSignup
                                                ? 'Accéder à ma liste'
                                                : 'Enregistrer l’avatar',
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.arrow_forward,
                                            size: 16,
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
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

  Widget _buildHeader(BuildContext context, AppPalette palette) {
    final backLabel = _isSignup ? 'Retour à l’inscription' : 'Retour';

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: backLabel,
            child: Tooltip(
              message: backLabel,
              child: Material(
                color: palette.surfaceLow,
                shape: CircleBorder(
                  side: BorderSide(color: palette.outlineVariant),
                ),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _saving
                      ? null
                      : () {
                          if (_isSignup) {
                            _backToRegistration();
                          } else {
                            context.pop();
                          }
                        },
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.arrow_back,
                      size: 18,
                      color: palette.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          const ShowFlixLogo(fontSize: 24),
          const Spacer(),
          TextButton(
            onPressed: _saving ? null : () => _save(skip: true),
            style: ButtonStyle(
              foregroundColor: WidgetStateProperty.resolveWith(
                (states) =>
                    states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.pressed)
                    ? palette.onSurface
                    : palette.onSurfaceVariant,
              ),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 4),
              ),
              minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
              textStyle: WidgetStatePropertyAll(
                GoogleFonts.oswald(
                  fontSize: 14,
                  height: 18 / 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            child: Text(_isSignup ? 'Passer' : 'Annuler'),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview(AppPalette palette, String fallbackText) {
    String? selectedLabel;
    for (final avatar in _presetAvatars) {
      if (avatar.asset == _selected) {
        selectedLabel = avatar.label;
        break;
      }
    }

    return Semantics(
      image: true,
      label: selectedLabel ?? 'Photo de profil sélectionnée',
      child: SizedBox(
        width: 112,
        height: 112,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: palette.surfaceLow,
                border: Border.all(color: palette.primary, width: 2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: AvatarView(
                key: const ValueKey('selected-avatar-preview'),
                avatar: _selected,
                fallbackText: fallbackText,
                size: 108,
                radius: 10,
              ),
            ),
            Positioned(
              right: -8,
              bottom: -8,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: palette.secondary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: palette.shadow,
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(Icons.check, size: 18, color: palette.onSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImportButton(BuildContext context, AppPalette palette) {
    return Material(
      color: palette.surfaceLow,
      borderRadius: BorderRadius.circular(3),
      child: InkWell(
        onTap: _saving ? null : _importPhoto,
        borderRadius: BorderRadius.circular(3),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: palette.outlineVariant),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.add_a_photo_outlined,
                size: 18,
                color: palette.primary,
              ),
              const SizedBox(width: 4),
              Text(
                'Importer une photo',
                style: GoogleFonts.oswald(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w600,
                  color: palette.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarOption(
    ({String asset, String label}) avatar,
    AppPalette palette,
    String fallbackText,
  ) {
    final selected = _selected == avatar.asset;
    final hovered = _hoveredAvatar == avatar.asset;

    return Semantics(
      button: true,
      selected: selected,
      label: avatar.label,
      child: Tooltip(
        message: avatar.label,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: _saving
                ? null
                : () => setState(() {
                    _selected = avatar.asset;
                    _hoveredAvatar = null;
                  }),
            onHover: (value) =>
                setState(() => _hoveredAvatar = value ? avatar.asset : null),
            borderRadius: BorderRadius.circular(14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOut,
              padding: EdgeInsets.all(selected ? 2 : 1),
              decoration: BoxDecoration(
                border: Border.all(
                  color: selected || hovered
                      ? palette.primary
                      : palette.outlineVariant,
                  width: selected ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: LayoutBuilder(
                  builder: (context, constraints) => ExcludeSemantics(
                    child: AvatarView(
                      avatar: avatar.asset,
                      fallbackText: fallbackText,
                      size: constraints.maxWidth,
                      radius: 11,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

## `lib/screens/auth/login_screen.dart`

```dart
import 'dart:async';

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
  static const _minimumTransitionDuration = Duration(milliseconds: 650);

  final _passwordController = TextEditingController();
  final _remotePseudoController = TextEditingController();
  final _passwordFocus = FocusNode();

  UserProfile? _selected;
  bool _remoteLoginMode = false;
  bool _rememberMe = false;
  bool _obscure = true;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    _remotePseudoController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _selectProfile(UserProfile profile) async {
    if (profile.rememberMe) {
      await _loginRemembered(profile);
      return;
    }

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

  Future<void> _loginRemembered(UserProfile profile) async {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _selected = profile;
      _passwordController.clear();
      _submitting = true;
      _error = null;
    });

    final transitionStartedAt = DateTime.now();
    try {
      _showLoginTransition(profile);
      final authenticated = await ref
          .read(authProvider.notifier)
          .loginRemembered(profile);
      await ref.read(settingsProvider.notifier).applyFromProfile(authenticated);
      await _waitForTransition(transitionStartedAt);
      if (!mounted) return;
      context.go('/accueil');
    } on AuthException catch (error) {
      if (!mounted) return;
      context.pop();
      setState(() {
        _submitting = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      context.pop();
      setState(() {
        _submitting = false;
        _error = 'Connexion impossible. Réessayez.';
      });
    }
  }

  Future<void> _submitPassword() async {
    final profile = _selected;
    final remotePseudo = _remotePseudoController.text.trim();
    if ((!_remoteLoginMode && profile == null) ||
        (_remoteLoginMode && remotePseudo.isEmpty)) {
      setState(() => _error = 'Saisissez votre pseudonyme.');
      return;
    }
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
    final transitionStartedAt = DateTime.now();
    try {
      final transitionProfile =
          profile ??
          UserProfile(
            pseudo: remotePseudo,
            passwordHash: '',
            passwordSalt: '',
            createdAt: DateTime.now(),
          );
      _showLoginTransition(transitionProfile);
      final authenticated = _remoteLoginMode
          ? await ref
                .read(authProvider.notifier)
                .loginByPseudo(
                  pseudo: remotePseudo,
                  password: password,
                  rememberMe: _rememberMe,
                )
          : await ref
                .read(authProvider.notifier)
                .login(
                  profile: profile!,
                  password: password,
                  rememberMe: _rememberMe,
                );
      await ref.read(settingsProvider.notifier).applyFromProfile(authenticated);
      await _waitForTransition(transitionStartedAt);
      if (!mounted) return;
      context.go('/accueil');
    } on AuthException catch (error) {
      if (!mounted) return;
      context.pop();
      setState(() {
        _submitting = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      context.pop();
      setState(() {
        _submitting = false;
        _error = 'Connexion impossible. Réessayez.';
      });
    }
  }

  void _showLoginTransition(UserProfile profile) {
    unawaited(context.push<void>('/connexion', extra: profile));
  }

  Future<void> _waitForTransition(DateTime startedAt) async {
    final remaining =
        _minimumTransitionDuration - DateTime.now().difference(startedAt);
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }
  }

  void _backToProfiles() {
    setState(() {
      _selected = null;
      _remoteLoginMode = false;
      _passwordController.clear();
      _remotePseudoController.clear();
      _error = null;
      _submitting = false;
    });
  }

  void _startRemoteLogin() {
    setState(() {
      _selected = null;
      _remoteLoginMode = true;
      _passwordController.clear();
      _remotePseudoController.clear();
      _rememberMe = false;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final profilesAsync = ref.watch(profilesProvider);
    final viewportHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _LoginHero(height: viewportHeight * .66),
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
                            style: TextButton.styleFrom(
                              foregroundColor: palette.onSurface,
                              textStyle: GoogleFonts.oswald(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            child: const Text('S’inscrire'),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.only(top: viewportHeight * .52),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: palette.background,
                            ),
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 120),
                              switchInCurve: Curves.easeOut,
                              switchOutCurve: Curves.easeOut,
                              child: _selected == null
                                  ? _remoteLoginMode
                                        ? _buildRemoteLogin()
                                        : _buildProfilePicker(profilesAsync)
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
        ),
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
            fontSize: 22,
            height: 1.05,
            color: palette.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Connectez-vous pour retrouver vos films et séries.',
          style: GoogleFonts.oswald(
            fontSize: 14,
            height: 1.25,
            color: palette.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        const AuthDividerLabel('Connectez-vous à votre compte'),
        const SizedBox(height: 8),
        profilesAsync.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (_, __) => _profilesError(),
          data: (profiles) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (profiles.isEmpty)
                  _noProfileCard()
                else
                  IgnorePointer(
                    ignoring: _submitting,
                    child: ProfileChoiceGrid(
                      profiles: profiles,
                      onSelect: _selectProfile,
                      onNew: () => context.go('/register'),
                    ),
                  ),
                if (profiles.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: _startRemoteLogin,
                      child: const Text(
                        'Se connecter avec un compte d’un autre appareil',
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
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
                        style: TextButton.styleFrom(
                          foregroundColor: palette.onSurface,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          minimumSize: const Size(0, 24),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          textStyle: GoogleFonts.oswald(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        child: const Text(
                          'Créer un compte',
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                          ),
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
          const SizedBox(height: 8),
          TextButton(
            onPressed: _startRemoteLogin,
            child: const Text('J’ai déjà un compte sur un autre appareil'),
          ),
        ],
      ),
    );
  }

  Widget _buildRemoteLogin() {
    final palette = AppPalette.of(context);
    return Column(
      key: const ValueKey('remote-login'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: _submitting ? null : _backToProfiles,
          icon: const Icon(Icons.arrow_back_rounded, size: 16),
          label: const Text('Retour aux profils de cet appareil'),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
            foregroundColor: palette.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Connexion multi-appareils',
          style: GoogleFonts.anton(fontSize: 22, color: palette.onSurface),
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: _remotePseudoController,
          label: 'Pseudonyme',
          hint: 'Votre pseudonyme',
          keyboardType: TextInputType.name,
          textInputAction: TextInputAction.next,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _passwordController,
          label: 'Mot de passe',
          hint: 'Votre mot de passe',
          obscureText: _obscure,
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
          Text(_error!, style: GoogleFonts.oswald(color: palette.error)),
        ],
        const SizedBox(height: 20),
        PrimaryActionButton(
          label: 'Se connecter',
          loading: _submitting,
          onPressed: _submitPassword,
        ),
        const SizedBox(height: 12),
        Text(
          'Cette première connexion nécessite Internet. Ensuite, vos données '
          'en cache resteront accessibles hors ligne.',
          textAlign: TextAlign.center,
          style: GoogleFonts.oswald(
            fontSize: 11,
            color: palette.onSurfaceVariant,
          ),
        ),
      ],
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
            'Votre profil local reste accessible hors ligne sur cet appareil.',
            textAlign: TextAlign.center,
            style: GoogleFonts.oswald(fontSize: 10.5, color: palette.outline),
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
        final itemWidth = ((constraints.maxWidth - 24) / 3).clamp(78.0, 104.0);
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final profile in profiles)
              ProfileChoiceTile(
                profile: profile,
                width: itemWidth,
                onTap: () => onSelect(profile),
              ),
            ProfileChoiceTile(width: itemWidth, onTap: onNew),
          ],
        );
      },
    );
  }
}

class _LoginHero extends StatelessWidget {
  const _LoginHero({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topOpacity = isDark ? .4 : .65;
    final middleOpacity = isDark ? .75 : .85;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Transform.scale(
              scale: 1.05,
              alignment: Alignment.topCenter,
              child: Image.asset(
                'assets/images/hero_login.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (_, __, ___) => const DecoratedBox(
                  decoration: BoxDecoration(gradient: BrandColors.gradient),
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    palette.background.withValues(alpha: topOpacity),
                    palette.background.withValues(alpha: middleOpacity),
                    palette.background,
                  ],
                  stops: const [0, .52, 1],
                ),
              ),
            ),
          ],
        ),
      ),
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
    final selectedProfile = profile;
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
                color: isNew ? palette.surfaceLow : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: isNew ? palette.outlineVariant : Colors.transparent,
                ),
              ),
              child: isNew
                  ? Icon(Icons.add_rounded, color: palette.onSurface, size: 28)
                  : AvatarView(
                      avatar: selectedProfile!.avatar,
                      fallbackText: selectedProfile.pseudo,
                      size: width,
                      radius: 5,
                    ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isNew ? 'Nouveau' : profile!.pseudo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.oswald(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isNew ? palette.onSurfaceVariant : palette.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
```

## `lib/screens/auth/login_transition_screen.dart`

```dart
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_palette.dart';
import '../../data/models/user_profile.dart';
import '../../widgets/avatar_view.dart';

class LoginTransitionScreen extends StatelessWidget {
  const LoginTransitionScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final avatarSize = math.max(
      0.0,
      math.min(208.0, math.min(size.width - 48, size.height * 0.28)),
    );

    return Scaffold(
      backgroundColor: BrandColors.ink,
      body: SafeArea(
        child: Center(
          child: Semantics(
            liveRegion: true,
            label: 'Connexion au compte en cours',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  image: true,
                  label: 'Avatar de ${profile.pseudo}',
                  child: AvatarView(
                    avatar: profile.avatar,
                    fallbackText: profile.pseudo,
                    size: avatarSize,
                    radius: 12,
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox.square(
                  dimension: 72,
                  child: CircularProgressIndicator(
                    strokeWidth: 4.5,
                    color: BrandColors.pink,
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    semanticsLabel: 'Chargement',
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
import '../../widgets/app_fields.dart';
import '../../widgets/auth_widgets.dart';
import '../../widgets/showflix_logo.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key, this.returnFromAvatar = false});

  final bool returnFromAvatar;

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

typedef RegisterScreen = SignupScreen;

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _pseudoController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _submitting = false;
  bool _initialized = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    if (widget.returnFromAvatar) {
      final profile = ref.read(authProvider);
      _pseudoController.text = profile?.pseudo ?? '';
      _rememberMe = profile?.rememberMe ?? true;
    }
    _initialized = true;
  }

  @override
  void dispose() {
    _pseudoController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (Validators.pseudo(_pseudoController.text) != null ||
        (!widget.returnFromAvatar &&
            Validators.password(_passwordController.text) != null)) {
      setState(() {
        _error = widget.returnFromAvatar
            ? 'Choisissez un prénom ou pseudo valide.'
            : 'Complétez tous les champs (mot de passe de 6 caractères minimum).';
      });
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      if (widget.returnFromAvatar) {
        await ref
            .read(authProvider.notifier)
            .updateCurrentProfile(
              pseudo: _pseudoController.text,
              rememberMe: _rememberMe,
            );
        if (!mounted) return;
        context.go('/avatar?source=signup');
        return;
      }

      final profile = await ref
          .read(authProvider.notifier)
          .register(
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
    } finally {
      if (!widget.returnFromAvatar) {
        ref.read(authProvider.notifier).finishRegistrationFlow();
      }
    }
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final viewportHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: palette.background,
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: 48),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SignupHero(height: viewportHeight * .58),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          controller: _pseudoController,
                          label: 'Prénom ou pseudo',
                          hint: 'Erza',
                          keyboardType: TextInputType.name,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.name],
                          underline: true,
                          labelGap: 4,
                          labelColor: isDark
                              ? palette.secondary
                              : palette.primary,
                          hintFontSize: 16,
                          textStyle: GoogleFonts.oswald(
                            fontSize: 16,
                            height: 1.5,
                            color: palette.onSurface,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
                          onChanged: (_) => _clearError(),
                        ),
                        if (!widget.returnFromAvatar) ...[
                          const SizedBox(height: 16),
                          AppTextField(
                            controller: _passwordController,
                            label: 'Mot de passe',
                            hint: '6 caractères minimum',
                            keyboardType: TextInputType.visiblePassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submit(),
                            autofillHints: const [AutofillHints.newPassword],
                            autocorrect: false,
                            enableSuggestions: false,
                            obscureText: _obscurePassword,
                            onChanged: (_) => _clearError(),
                            underline: true,
                            labelGap: 4,
                            labelColor: isDark
                                ? palette.secondary
                                : palette.primary,
                            hintFontSize: 16,
                            textStyle: GoogleFonts.oswald(
                              fontSize: 16,
                              height: 1.5,
                              color: palette.onSurface,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 10,
                            ),
                            suffix: IconButton(
                              tooltip: _obscurePassword
                                  ? 'Afficher le mot de passe'
                                  : 'Masquer le mot de passe',
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              constraints: const BoxConstraints.tightFor(
                                width: 36,
                                height: 36,
                              ),
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              icon: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 120),
                                child: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  key: ValueKey(_obscurePassword),
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Une connexion Internet est nécessaire pour créer '
                            'et vérifier votre pseudo. Le compte sera ensuite '
                            'conservé sur cet appareil pour un usage hors ligne.',
                            style: GoogleFonts.oswald(
                              fontSize: 11.5,
                              height: 1.4,
                              color: palette.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Theme(
                          data: Theme.of(context).copyWith(
                            checkboxTheme: CheckboxThemeData(
                              fillColor: WidgetStateProperty.resolveWith(
                                (states) =>
                                    states.contains(WidgetState.selected)
                                    ? palette.primary
                                    : palette.surfaceLow,
                              ),
                              checkColor: const WidgetStatePropertyAll(
                                Colors.white,
                              ),
                              side: BorderSide(color: palette.outlineVariant),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 44),
                            child: RememberMeTile(
                              value: _rememberMe,
                              compact: true,
                              onChanged: _submitting
                                  ? (_) {}
                                  : (value) =>
                                        setState(() => _rememberMe = value),
                            ),
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 8),
                          Semantics(
                            liveRegion: true,
                            label: _error,
                            child: ExcludeSemantics(
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.errorContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _error!,
                                  style: GoogleFonts.oswald(
                                    fontSize: 14,
                                    height: 1.4,
                                    color: palette.onErrorContainer,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Center(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _submitting ? null : _submit,
                              style: ButtonStyle(
                                minimumSize: const WidgetStatePropertyAll(
                                  Size(0, 48),
                                ),
                                padding: const WidgetStatePropertyAll(
                                  EdgeInsets.symmetric(horizontal: 24),
                                ),
                                elevation: const WidgetStatePropertyAll(0),
                                shape: const WidgetStatePropertyAll(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(3),
                                    ),
                                  ),
                                ),
                                backgroundColor:
                                    WidgetStateProperty.resolveWith((states) {
                                      final active =
                                          states.contains(
                                            WidgetState.pressed,
                                          ) ||
                                          states.contains(WidgetState.hovered);
                                      if (active) {
                                        return isDark
                                            ? palette.primary
                                            : palette.primaryContainer;
                                      }
                                      return isDark
                                          ? palette.primaryContainer
                                          : palette.primary;
                                    }),
                                foregroundColor:
                                    WidgetStateProperty.resolveWith((states) {
                                      final active =
                                          states.contains(
                                            WidgetState.pressed,
                                          ) ||
                                          states.contains(WidgetState.hovered);
                                      if (active) {
                                        return isDark
                                            ? palette.onPrimary
                                            : palette.onPrimaryContainer;
                                      }
                                      return isDark
                                          ? palette.onPrimaryContainer
                                          : palette.onPrimary;
                                    }),
                                textStyle: WidgetStatePropertyAll(
                                  GoogleFonts.oswald(
                                    fontSize: 16,
                                    height: 1.25,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              child: _submitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            widget.returnFromAvatar
                                                ? 'Continuer vers mon avatar'
                                                : 'Commencer sur ShowFlix',
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.arrow_forward,
                                            size: 16,
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        if (!widget.returnFromAvatar) ...[
                          const SizedBox(height: 8),
                          Center(
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'Déjà un compte ? ',
                                  style: GoogleFonts.oswald(
                                    fontSize: 14,
                                    height: 20 / 14,
                                    color: palette.onSurfaceVariant,
                                  ),
                                ),
                                TextButton(
                                  onPressed: _submitting
                                      ? null
                                      : () => context.go('/login'),
                                  style: ButtonStyle(
                                    foregroundColor:
                                        WidgetStateProperty.resolveWith(
                                          (states) =>
                                              states.contains(
                                                    WidgetState.hovered,
                                                  ) ||
                                                  states.contains(
                                                    WidgetState.pressed,
                                                  )
                                              ? palette.primary
                                              : palette.onSurface,
                                        ),
                                    padding: const WidgetStatePropertyAll(
                                      EdgeInsets.symmetric(horizontal: 4),
                                    ),
                                    minimumSize: const WidgetStatePropertyAll(
                                      Size(0, 44),
                                    ),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    textStyle: WidgetStatePropertyAll(
                                      GoogleFonts.oswald(
                                        fontSize: 14,
                                        height: 20 / 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  child: const Text(
                                    'Se connecter',
                                    style: TextStyle(
                                      decoration: TextDecoration.underline,
                                      decorationThickness: 1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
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

class _SignupHero extends StatelessWidget {
  const _SignupHero({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = palette.background;

    return SizedBox(
      height: height,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Transform.scale(
              scale: 1.05,
              child: Image.asset(
                'assets/images/hero_login.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    background.withValues(alpha: isDark ? .4 : .65),
                    background.withValues(alpha: isDark ? .8 : .85),
                    background,
                  ],
                  stops: const [0, .5, 1],
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.paddingOf(context).top + 24,
              left: 24,
              right: 24,
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: const ShowFlixLogo(fontSize: 24),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: TextButton(
                      onPressed: () => context.go('/login'),
                      style: ButtonStyle(
                        foregroundColor: WidgetStateProperty.resolveWith(
                          (states) =>
                              states.contains(WidgetState.hovered) ||
                                  states.contains(WidgetState.pressed)
                              ? palette.primary
                              : palette.onSurface,
                        ),
                        padding: const WidgetStatePropertyAll(
                          EdgeInsets.symmetric(horizontal: 8),
                        ),
                        minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
                        textStyle: WidgetStatePropertyAll(
                          GoogleFonts.oswald(
                            fontSize: 14,
                            height: 18 / 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      child: const Text('Se connecter'),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Créer un compte',
                    style: GoogleFonts.anton(
                      fontSize: 22,
                      height: 28 / 22,
                      color: palette.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Organisez vos films et séries en quelques secondes.',
                    style: GoogleFonts.oswald(
                      fontSize: 14,
                      height: 20 / 14,
                      color: palette.onSurfaceVariant,
                    ),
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
import '../../widgets/app_buttons.dart';
import '../../widgets/empty_state.dart';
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

class _ListDetailBody extends ConsumerStatefulWidget {
  const _ListDetailBody({required this.detail});

  final SharedListDetail detail;

  @override
  ConsumerState<_ListDetailBody> createState() => _ListDetailBodyState();
}

class _ListDetailBodyState extends ConsumerState<_ListDetailBody> {
  final _searchController = TextEditingController();
  int _status = 0;
  SharedListDetail get detail => widget.detail;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final palette = AppPalette.of(context);
    final detail = widget.detail;
    final list = detail.list;
    final query = _searchController.text.trim().toLowerCase();
    final visibleItems = detail.items.where((item) {
      final statusMatches =
          _status == 0 ||
          (_status == 1 && !item.titre.vu) ||
          (_status == 2 && item.titre.vu);
      final queryMatches =
          query.isEmpty ||
          item.titre.nom.toLowerCase().contains(query) ||
          item.titre.genreLabel.toLowerCase().contains(query);
      return statusMatches && queryMatches;
    }).toList();

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Liste partagée'),
        actions: [
          if (!detail.isOwner)
            TextButton(onPressed: null, child: const Text('Lecture seule')),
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
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(10),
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
                      size: 28,
                      radius: 14,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sélection de ${detail.owner.pseudo}',
                            style: GoogleFonts.oswald(
                              fontSize: 11,
                              color: palette.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            '${formatCount(detail.items.length, 'titre')} partagés · Films & Séries',
                            style: GoogleFonts.oswald(
                              fontSize: 11,
                              color: palette.outline,
                            ),
                          ),
                        ],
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
                const SizedBox(height: 8),
                if (!detail.isOwner) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryActionButton(
                      label: 'Importer toute la liste',
                      icon: Icons.download_rounded,
                      height: 34,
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
            const SizedBox(height: 8),
            Row(
              children: [
                for (var index = 0; index < 3; index++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: index == 2 ? 0 : 4),
                      child: _SharedFilterTab(
                        label: [
                          'Tout (${detail.items.length})',
                          'À voir (${detail.items.where((i) => !i.titre.vu).length})',
                          'Déjà vus (${detail.items.where((i) => i.titre.vu).length})',
                        ][index],
                        selected: _status == index,
                        onTap: () => setState(() => _status = index),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 36,
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                style: GoogleFonts.oswald(
                  fontSize: 12,
                  color: palette.onSurface,
                ),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded, size: 16),
                  hintText: 'Rechercher un titre ou un genre…',
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 0,
                    horizontal: 8,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            for (final item in visibleItems)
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
      builder: (_) => _AddTitlesSheet(listId: listId, existingNames: existing),
    );
    ref.invalidate(sharedListDetailProvider(listId));
    ref.invalidate(mySharedListsProvider);
    if (added == true && context.mounted) {
      AppSnackBar.show(context, 'Titres ajoutés à la liste.');
    }
  }

  Future<void> _toggleVisibility(BuildContext context, WidgetRef ref) async {
    final list = detail.list;
    await ref
        .read(sharedListRepositoryProvider)
        .update(list.copyWith(isPublic: !list.isPublic));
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
    await ref.read(sharedListRepositoryProvider).delete(list.id!, list.ownerId);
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
    final imported = await ref.read(titresProvider.notifier).importTitre(titre);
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
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              width: 48,
              height: 70,
              child: PosterImage(path: titre.imagePath, title: titre.nom),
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
          SizedBox(
            width: 92,
            child: TextButton.icon(
              onPressed: isOwner ? onRemove : onImport,
              icon: Icon(
                isOwner ? Icons.close_rounded : Icons.download_rounded,
                size: 12,
              ),
              label: Text(
                isOwner ? 'Retirer' : 'Ajouter à ma liste',
                maxLines: 1,
                style: GoogleFonts.oswald(fontSize: 9),
              ),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 28),
                padding: const EdgeInsets.symmetric(horizontal: 3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SharedFilterTab extends StatelessWidget {
  const _SharedFilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return SizedBox(
      height: 30,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: selected ? palette.secondary : palette.surfaceLow,
          foregroundColor: selected ? palette.onSecondary : palette.onSurface,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          minimumSize: Size.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: GoogleFonts.oswald(fontSize: 10)),
        ),
      ),
    );
  }
}

class _AddTitlesSheet extends ConsumerStatefulWidget {
  const _AddTitlesSheet({required this.listId, required this.existingNames});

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
                    final alreadyInList =
                        widget.existingNames.contains(titre.nom) ||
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
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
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
    await ref
        .read(sharedListRepositoryProvider)
        .update(list.copyWith(isPublic: !list.isPublic));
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
    await ref.read(sharedListRepositoryProvider).delete(list.id!, list.ownerId);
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
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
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
              else if (data.friendshipStatus == 'outgoing')
                const SecondaryActionButton(
                  label: 'Demande envoyée',
                  icon: Icons.schedule_rounded,
                  height: 42,
                  onPressed: null,
                )
              else if (data.friendshipStatus == 'incoming')
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Refuser la demande',
                      onPressed: () => _declineFriendRequest(context, ref),
                      icon: const Icon(Icons.close_rounded),
                    ),
                    PrimaryActionButton(
                      label: 'Accepter',
                      icon: Icons.check_rounded,
                      height: 42,
                      onPressed: () => _acceptFriendRequest(context, ref),
                    ),
                  ],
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
              _FriendStat(value: '${data.sharedLists.length}', label: 'Listes'),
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
                style: GoogleFonts.oswald(fontSize: 11, color: palette.outline),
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
            style: GoogleFonts.oswald(fontSize: 10.5, color: palette.outline),
          ),
        ),
      ],
    );
  }

  Widget _statDivider(AppPalette palette) {
    return Container(width: 1, height: 38, color: palette.outlineVariant);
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
    ref.invalidate(friendRequestsProvider);
    ref.invalidate(friendsProvider);
    ref.invalidate(friendSuggestionsProvider);
    ref.invalidate(friendsCountProvider);
    if (!context.mounted) return;
    AppSnackBar.show(context, 'Demande d’amitié envoyée.');
  }

  Future<void> _acceptFriendRequest(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final me = ref.read(authProvider);
    if (me?.id == null) return;
    await ref
        .read(friendRepositoryProvider)
        .acceptFriendRequest(me!.id!, friendId);
    ref.invalidate(friendProfileProvider(friendId));
    ref.invalidate(friendRequestsProvider);
    ref.invalidate(friendsProvider);
    ref.invalidate(friendsCountProvider);
    if (!context.mounted) return;
    AppSnackBar.show(context, 'Demande acceptée.');
  }

  Future<void> _declineFriendRequest(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final me = ref.read(authProvider);
    if (me?.id == null) return;
    await ref
        .read(friendRepositoryProvider)
        .declineFriendRequest(me!.id!, friendId);
    ref.invalidate(friendProfileProvider(friendId));
    ref.invalidate(friendRequestsProvider);
    ref.invalidate(friendSuggestionsProvider);
    if (!context.mounted) return;
    AppSnackBar.show(context, 'Demande refusée.');
  }

  Future<void> _removeFriend(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Retirer cet ami ?',
      message: 'Vous ne verrez plus ses listes partagées. Vous pourrez le ré-ajouter plus tard.',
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

  Future<void> _import(BuildContext context, WidgetRef ref, Titre titre) async {
    final imported = await ref.read(titresProvider.notifier).importTitre(titre);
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
                  child: PosterImage(path: titre.imagePath, title: titre.nom),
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
import 'dart:async';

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
    final friendRequestsAsync = ref.watch(friendRequestsProvider);
    final listsAsync = ref.watch(mySharedListsProvider);
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: [
            Row(
              children: [
                SurfaceIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Retour à la liste',
                  onPressed: () => context.go('/accueil'),
                ),
                Expanded(
                  child: Text(
                    'Profil',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.anton(
                      fontSize: 16,
                      color: palette.onSurface,
                    ),
                  ),
                ),
                SurfaceIconButton(
                  icon: Icons.settings_outlined,
                  tooltip: 'Réglages',
                  onPressed: () => context.go('/reglages'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Center(
              child: Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: palette.primary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: AvatarView(
                          avatar: user.avatar,
                          fallbackText: user.pseudo,
                          size: 84,
                          radius: 12,
                        ),
                      ),
                      Positioned(
                        right: -5,
                        bottom: -5,
                        child: Material(
                          color: palette.secondary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () =>
                                context.push('/avatar?source=settings'),
                            child: const SizedBox(
                              width: 28,
                              height: 28,
                              child: Icon(
                                Icons.edit_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    user.pseudo,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.anton(
                      fontSize: 20,
                      height: 1.05,
                      color: palette.onSurface,
                    ),
                  ),
                  Text(
                    '@${user.pseudo} · ${user.memberSinceLabel}',
                    style: GoogleFonts.oswald(
                      fontSize: 11,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Text(
                      user.bio.trim().isEmpty
                          ? 'Ajoutez une bio pour présenter vos goûts cinéma.'
                          : user.bio,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.oswald(
                        fontSize: 11.5,
                        height: 1.35,
                        color: user.bio.trim().isEmpty
                            ? palette.outline
                            : palette.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: PrimaryActionButton(
                          label: 'Avatar',
                          icon: Icons.photo_camera_outlined,
                          height: 40,
                          onPressed: () =>
                              context.push('/avatar?source=settings'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SecondaryActionButton(
                          label: 'Partager',
                          icon: Icons.ios_share_rounded,
                          height: 40,
                          onPressed: () => showShareListsSheet(context, ref),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _ProfileStat(
                  value: '${dashboard?.totalCount ?? 0}',
                  label: 'Titres',
                ),
                const SizedBox(width: 8),
                _ProfileStat(
                  value: dashboard?.averageNote == null
                      ? '—'
                      : formatNote(dashboard!.averageNote),
                  label: 'Moyenne',
                  accent: palette.star,
                  suffix: Icons.star_rounded,
                ),
                const SizedBox(width: 8),
                _ProfileStat(
                  value: '${friendsAsync.value?.length ?? 0}',
                  label: 'Amis',
                ),
              ],
            ),
            SectionHeader(
              title: 'Genres préférés',
              padding: const EdgeInsets.only(top: 14, bottom: 8),
            ),
            if (dashboard == null || dashboard.genres.isEmpty)
              Text(
                'Vos genres préférés apparaîtront après vos premiers titres.',
                style: GoogleFonts.oswald(
                  fontSize: 11.5,
                  color: palette.onSurfaceVariant,
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = (constraints.maxWidth - 8) / 2;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final genre in dashboard.genres.take(4))
                        SizedBox(
                          width: width,
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_box_rounded,
                                size: 15,
                                color: palette.primary,
                              ),
                              const SizedBox(width: 5),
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
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            SectionHeader(
              title: 'Amis',
              trailing: 'Ajouter',
              padding: const EdgeInsets.only(top: 12, bottom: 8),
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
                        'Aucun ami pour l’instant. Envoyez une demande pour '
                        'partager vos listes après acceptation.',
                    actionLabel: 'Ajouter un ami',
                    onAction: () => showAddFriendSheet(context, ref),
                  );
                }
                return Column(
                  children: [
                    for (final friend in friends)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: _FriendBubble(friend: friend),
                      ),
                  ],
                );
              },
            ),
            friendRequestsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => Text(
                'Impossible de charger les demandes d’amitié.',
                style: GoogleFonts.oswald(color: palette.error),
              ),
              data: (requests) {
                if (requests.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'Demandes reçues',
                      trailing: '${requests.length}',
                      padding: const EdgeInsets.only(top: 12, bottom: 8),
                    ),
                    for (final requester in requests)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: palette.surfaceLow,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              AvatarView(
                                avatar: requester.avatar,
                                fallbackText: requester.pseudo,
                                size: 40,
                                radius: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  requester.pseudo,
                                  style: GoogleFonts.oswald(
                                    fontSize: 13,
                                    color: palette.onSurface,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Refuser',
                                onPressed: () async {
                                  await ref
                                      .read(friendRepositoryProvider)
                                      .declineFriendRequest(
                                        user.id!,
                                        requester.id!,
                                      );
                                  ref.invalidate(friendRequestsProvider);
                                  ref.invalidate(friendSuggestionsProvider);
                                },
                                icon: const Icon(Icons.close_rounded),
                              ),
                              IconButton(
                                tooltip: 'Accepter',
                                onPressed: () async {
                                  await ref
                                      .read(friendRepositoryProvider)
                                      .acceptFriendRequest(
                                        user.id!,
                                        requester.id!,
                                      );
                                  ref.invalidate(friendRequestsProvider);
                                  ref.invalidate(friendsProvider);
                                  ref.invalidate(friendsCountProvider);
                                  ref.invalidate(friendSuggestionsProvider);
                                },
                                icon: const Icon(Icons.check_rounded),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            SectionHeader(
              title: 'Listes partagées',
              trailing: 'Créer',
              padding: const EdgeInsets.only(top: 12, bottom: 8),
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
  const _ProfileStat({
    required this.value,
    required this.label,
    this.accent,
    this.suffix,
  });

  final String value;
  final String label;
  final Color? accent;
  final IconData? suffix;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: AppPalette.cardSurface(context),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: palette.outlineVariant),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: GoogleFonts.anton(
                    fontSize: 18,
                    height: 1,
                    color: accent ?? palette.onSurface,
                  ),
                ),
                if (suffix != null)
                  Icon(suffix, size: 13, color: accent ?? palette.secondary),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.oswald(
                fontSize: 9.5,
                color: palette.onSurfaceVariant,
              ),
            ),
          ],
        ),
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
    return Material(
      color: palette.surfaceLowest,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => context.push('/ami/${friend.id}'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: palette.outlineVariant),
          ),
          child: Row(
            children: [
              AvatarView(
                avatar: friend.avatar,
                fallbackText: friend.pseudo,
                size: 38,
                radius: 19,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      friend.pseudo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.oswald(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: palette.onSurface,
                      ),
                    ),
                    Text(
                      'Consulter son profil et ses listes',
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
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: palette.onSurfaceVariant,
              ),
            ],
          ),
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
          isPublic ? 'Collection visible par vos amis' : 'Collection privée',
          style: GoogleFonts.oswald(fontSize: 10.5, color: palette.outline),
        ),
      ],
    );
  }
}

Future<void> showAddFriendSheet(BuildContext context, WidgetRef ref) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _AddFriendSheet(),
  );
}

class _AddFriendSheet extends ConsumerStatefulWidget {
  const _AddFriendSheet();

  @override
  ConsumerState<_AddFriendSheet> createState() => _AddFriendSheetState();
}

class _AddFriendSheetState extends ConsumerState<_AddFriendSheet> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  String _searchQuery = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _search(String value) {
    _debounce?.cancel();
    setState(() => _searchQuery = '');
    final query = value.trim();
    if (query.length < 2) return;
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _searchQuery = query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final query = _searchQuery;
    final results = query.length < 2
        ? null
        : ref.watch(friendSearchResultsProvider(query));
    final screenHeight = MediaQuery.sizeOf(context).height;
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: (screenHeight - keyboardHeight) * .78,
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
                'Recherchez le pseudo d’un utilisateur ShowFlix.',
                style: GoogleFonts.oswald(
                  fontSize: 12.5,
                  height: 1.45,
                  color: palette.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: _search,
                decoration: InputDecoration(
                  labelText: 'Pseudo',
                  hintText: 'Saisissez au moins 2 caractères',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Effacer la recherche',
                          onPressed: () {
                            _searchController.clear();
                            _search('');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: query.length < 2
                    ? Center(
                        child: Text(
                          'La recherche fonctionne avec votre compte en ligne.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.oswald(
                            fontSize: 12,
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                      )
                    : results!.when(
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (error, _) => Center(
                          child: Text(
                            'Recherche impossible. Vérifiez votre connexion '
                            'Internet puis réessayez.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.oswald(
                              fontSize: 13,
                              color: palette.error,
                            ),
                          ),
                        ),
                        data: (profiles) {
                          if (profiles.isEmpty) {
                            return Center(
                              child: Text(
                                'Aucun utilisateur disponible ne correspond à '
                                '« $query ». Vérifiez le pseudo ou essayez un '
                                'autre début.',
                                textAlign: TextAlign.center,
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
                            itemCount: profiles.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final profile = profiles[index];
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
                                      child: Text(
                                        profile.pseudo,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.oswald(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: palette.onSurface,
                                        ),
                                      ),
                                    ),
                                    FilledButton(
                                      onPressed: () => _sendRequest(profile),
                                      style: FilledButton.styleFrom(
                                        minimumSize: const Size(0, 40),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                        ),
                                      ),
                                      child: const Text('Demander'),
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
      ),
    );
  }

  Future<void> _sendRequest(UserProfile profile) async {
    final me = ref.read(authProvider);
    final friendId = profile.id;
    if (me?.id == null || friendId == null) return;
    try {
      await ref.read(friendRepositoryProvider).addFriend(me!.id!, friendId);
      ref
        ..invalidate(friendRequestsProvider)
        ..invalidate(friendsProvider)
        ..invalidate(friendSuggestionsProvider)
        ..invalidate(friendProfileProvider)
        ..invalidate(friendSearchResultsProvider(_searchQuery))
        ..invalidate(friendsCountProvider);
      if (mounted) {
        AppSnackBar.show(
          context,
          'Demande enregistrée pour ${profile.pseudo}.',
        );
      }
    } catch (error) {
      if (mounted) {
        AppSnackBar.show(context, 'Impossible d’envoyer la demande : $error');
      }
    }
  }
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
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 110),
          children: [
            Row(
              children: [
                SurfaceIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Retour au profil',
                  onPressed: () => context.go('/profil'),
                ),
                Expanded(
                  child: Text(
                    'Paramètres',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.anton(
                      fontSize: 16,
                      color: palette.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
            const SizedBox(height: 8),
            _SettingsCard(
              children: [
                InkWell(
                  onTap: () => context.push('/profil/modifier'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        AvatarView(
                          avatar: user?.avatar,
                          fallbackText: user?.pseudo ?? '?',
                          size: 40,
                          radius: 10,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            user?.pseudo ?? 'Profil',
                            style: GoogleFonts.oswald(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: palette.onSurface,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 19,
                          color: palette.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SectionHeader(
              title: 'Apparence & lecture',
              compact: true,
              padding: const EdgeInsets.only(top: 10, bottom: 6),
            ),
            _SettingsCard(
              children: [
                _SwitchTile(
                  icon: Icons.dark_mode_outlined,
                  title: 'Mode sombre',
                  subtitle: 'Interface nuit profonde',
                  value: settings.isDark,
                  onChanged: (value) =>
                      ref.read(settingsProvider.notifier).setDarkMode(value),
                ),
                Divider(color: palette.outlineVariant, height: 1),
                _SwitchTile(
                  icon: Icons.play_circle_outline_rounded,
                  title: 'Lecture automatique',
                  subtitle: 'Bandes-annonces dans les fiches',
                  value: settings.autoplayTrailers,
                  onChanged: (value) =>
                      ref.read(settingsProvider.notifier).setAutoplay(value),
                ),
              ],
            ),
            SectionHeader(
              title: 'Notifications & partage',
              compact: true,
              padding: const EdgeInsets.only(top: 10, bottom: 6),
            ),
            _SettingsCard(
              children: [
                _SwitchTile(
                  icon: Icons.notifications_none_rounded,
                  title: 'Rappels de sorties',
                  subtitle: 'Nouveaux épisodes suivis',
                  value: settings.notificationsEnabled,
                  onChanged: (value) => ref
                      .read(settingsProvider.notifier)
                      .setNotifications(value),
                ),
                Divider(color: palette.outlineVariant, height: 1),
                _SwitchTile(
                  icon: Icons.visibility_outlined,
                  title: 'Liste publique',
                  subtitle: 'Accessible par vos amis',
                  value: settings.isPublic,
                  onChanged: (value) =>
                      ref.read(settingsProvider.notifier).setPublic(value),
                ),
              ],
            ),
            SectionHeader(
              title: 'Recherche TMDB',
              compact: true,
              padding: const EdgeInsets.only(top: 10, bottom: 6),
            ),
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
            SectionHeader(
              title: 'Compte',
              compact: true,
              padding: const EdgeInsets.only(top: 10, bottom: 6),
            ),
            _SettingsCard(
              children: [
                _SettingsTile(
                  icon: Icons.account_circle_outlined,
                  title: 'Modifier l’avatar',
                  subtitle: '',
                  onTap: () => context.push('/avatar?source=settings'),
                ),
                Divider(color: palette.outlineVariant, height: 1),
                _SettingsTile(
                  icon: Icons.insights_outlined,
                  title: 'Statistiques du compte',
                  subtitle: '',
                  onTap: () => context.push('/profil/statistiques'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SecondaryActionButton(
              label: 'Se déconnecter',
              icon: Icons.logout_rounded,
              onPressed: () => _logout(context, ref),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: palette.errorContainer,
                  foregroundColor: palette.onErrorContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () => _deleteAccount(context, ref),
                icon: const Icon(Icons.delete_outline_rounded, size: 17),
                label: const Text('Supprimer le compte'),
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

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppPalette.cardSurface(context),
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
          Icon(icon, size: 19, color: palette.primary),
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
                if (subtitle.isNotEmpty) ...[
                  if (subtitle.isNotEmpty) ...[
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
                ],
              ],
            ),
          ),
          Switch.adaptive(value: value, onChanged: onChanged),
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
    final hasBuildKey =
        ApiConfig.tmdbApiKey.isNotEmpty || ApiConfig.tmdbReadToken.isNotEmpty;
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
                style: GoogleFonts.oswald(fontSize: 11, color: palette.success),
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
              style: GoogleFonts.oswald(fontSize: 12, color: palette.error),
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
        color: AppPalette.cardSurface(context),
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
                    icon: Icons.bar_chart_outlined,
                    activeIcon: Icons.bar_chart_rounded,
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
                top: -16,
                child: Semantics(
                  button: true,
                  label: 'Ajouter un titre',
                  child: GestureDetector(
                    onTap: onAdd,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? palette.primaryContainer
                            : palette.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: palette.surface, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: BrandColors.purple.withValues(alpha: 0.38),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        size: 28,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? palette.onPrimaryContainer
                            : palette.onPrimary,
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
    final color = active ? palette.onSurface : palette.onSurfaceVariant;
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
                fontSize: 12,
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
import 'dart:convert';
import 'dart:math';
import 'dart:ui' show FontFeature, ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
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
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final titlesAsync = ref.watch(titresProvider);
    final query = ref.watch(titreQueryProvider);
    final visibleAsync = ref.watch(visibleTitresProvider);
    final allTitles = titlesAsync.value ?? const <Titre>[];
    final visibleCount = visibleAsync.value?.length ?? 0;
    final remaining = allTitles
        .where((titre) => !titre.vu)
        .fold<int>(0, (sum, titre) => sum + titre.duree);

    ref.listen<int>(listRevealProvider, (previous, next) {
      if (next == 0 || next == previous) return;
      _searchController.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) return;
        _scrollController.jumpTo(0);
      });
    });

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => ref.read(titresProvider.notifier).refresh(),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: ShowFlixLogo(fontSize: 26),
                          ),
                        ),
                      ),
                      Text(
                        '$visibleCount titre${visibleCount > 1 ? 's' : ''}',
                        style: GoogleFonts.oswald(
                          fontSize: 14,
                          height: 20 / 14,
                          color: palette.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 10),
                      SurfaceIconButton(
                        icon: Icons.share_rounded,
                        tooltip: 'Partager ma liste',
                        onPressed: () => _openShareDialog(allTitles),
                      ),
                      const SizedBox(width: 8),
                      SurfaceIconButton(
                        icon: Icons.bar_chart_rounded,
                        tooltip: 'Tableau de bord et statistiques',
                        foreground:
                            Theme.of(context).brightness == Brightness.light
                            ? palette.primary
                            : palette.onSurface,
                        onPressed: () => context.go('/stats'),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _StatusTabs(
                  seen: query.seen,
                  onChanged: (seen) {
                    ref.read(titreQueryProvider.notifier).setSeen(seen);
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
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
                        sort: query.sort,
                        genre: query.genres.isEmpty ? null : query.genres.first,
                        onSearch: (value) => ref
                            .read(titreQueryProvider.notifier)
                            .setSearch(value),
                        onSort: (sort) =>
                            ref.read(titreQueryProvider.notifier).setSort(sort),
                        onFilter: (genre) => ref
                            .read(titreQueryProvider.notifier)
                            .setGenres(genre.isEmpty ? const {} : {genre}),
                      ),
                    ],
                  ),
                ),
              ),
              ..._buildContent(
                titlesAsync: titlesAsync,
                visibleAsync: visibleAsync,
                allTitles: allTitles,
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 84)),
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
  }) {
    if (titlesAsync.isLoading && allTitles.isEmpty) {
      return [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
              childAspectRatio: 0.92,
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
      return [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
          sliver: SliverToBoxAdapter(
            child: _EmptyResults(
              message: 'Aucun titre dans ce genre pour le moment.',
            ),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.88,
          ),
          delegate: SliverChildBuilderDelegate((context, index) {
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
          }, childCount: visible.length),
        ),
      ),
    ];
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
    final selected = await _showBlurredModal<Titre>(
      context,
      label: 'Suggestion de ce soir',
      child: _RouletteDialog(
        titles: pool,
        onOpenTitle: (titre) =>
            Navigator.of(context, rootNavigator: true).pop(titre),
      ),
    );
    if (!mounted || selected?.id == null) return;
    final titleId = selected!.id!;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    context.push('/titre/$titleId');
  }

  Future<void> _openShareDialog(List<Titre> titles) {
    return _showBlurredModal<void>(
      context,
      label: 'Partager ma liste',
      child: _ShareListDialog(titles: titles),
    );
  }

  /// Empile une page seulement une fois la feuille/bottom sheet refermée.
  void _openAfterSheetClose(String location) {
    Future<void>.delayed(const Duration(milliseconds: 260), () {
      if (mounted) context.push(location);
    });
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
                      _openAfterSheetClose('/titre/${titre.id}');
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
                      _openAfterSheetClose('/titre/${titre.id}/modifier');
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
                    Future<void>.delayed(const Duration(milliseconds: 260), () {
                      if (mounted) {
                        showAddToSharedListSheet(context, ref, titre);
                      }
                    });
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: palette.error,
                  ),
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

Future<T?> _showBlurredModal<T>(
  BuildContext context, {
  required String label,
  required Widget child,
}) {
  final palette = AppPalette.of(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: label,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: label,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: () => Navigator.of(dialogContext).maybePop(),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: ColoredBox(
                    color: palette.surface.withValues(alpha: 0.82),
                  ),
                ),
              ),
            ),
            Center(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 384),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _RouletteDialog extends StatefulWidget {
  const _RouletteDialog({required this.titles, required this.onOpenTitle});

  final List<Titre> titles;
  final ValueChanged<Titre> onOpenTitle;

  @override
  State<_RouletteDialog> createState() => _RouletteDialogState();
}

class _RouletteDialogState extends State<_RouletteDialog> {
  final _random = Random();
  late Titre _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.titles[_random.nextInt(widget.titles.length)];
  }

  void _reroll() {
    setState(() {
      _selected = widget.titles[_random.nextInt(widget.titles.length)];
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final actionColor = isDark ? palette.primaryContainer : palette.primary;
    final actionForeground = isDark
        ? palette.onPrimaryContainer
        : palette.onPrimary;

    return Material(
      color: AppPalette.cardSurface(context),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: palette.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PosterImage(path: _selected.imagePath, title: _selected.nom),
                Positioned(
                  top: 12,
                  left: 12,
                  child: _RouletteTypeBadge(
                    label: _selected.badgeLabel,
                    palette: palette,
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Tooltip(
                    message: 'Fermer la suggestion',
                    child: Material(
                      color: palette.surface.withValues(alpha: 0.9),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.of(context).pop(),
                        child: const SizedBox(
                          width: 36,
                          height: 36,
                          child: Icon(Icons.close_rounded, size: 20),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Suggestion de ce soir',
                  style: GoogleFonts.oswald(
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? palette.secondary : palette.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _selected.nom,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.anton(
                    fontSize: 20,
                    height: 24 / 20,
                    color: palette.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_selected.genreLabel} · ${_selected.annee} · '
                  '${_selected.durationLabel} · ${_selected.plateforme}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.oswald(
                    fontSize: 14,
                    height: 20 / 14,
                    color: palette.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton.icon(
                          onPressed: _reroll,
                          icon: const Icon(Icons.casino, size: 18),
                          label: const Text('Relancer'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.onSurface,
                            backgroundColor: palette.surfaceLow,
                            side: BorderSide(color: palette.outlineVariant),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            textStyle: GoogleFonts.oswald(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: FilledButton(
                          onPressed: () => widget.onOpenTitle(_selected),
                          style: FilledButton.styleFrom(
                            backgroundColor: actionColor,
                            foregroundColor: actionForeground,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            textStyle: GoogleFonts.oswald(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          child: const Text('Voir la fiche'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RouletteTypeBadge extends StatelessWidget {
  const _RouletteTypeBadge({required this.label, required this.palette});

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

class _ShareListDialog extends StatefulWidget {
  const _ShareListDialog({required this.titles});

  final List<Titre> titles;

  @override
  State<_ShareListDialog> createState() => _ShareListDialogState();
}

class _ShareListDialogState extends State<_ShareListDialog> {
  String _scope = 'all';
  bool _copied = false;
  late final TextEditingController _linkController;

  @override
  void initState() {
    super.initState();
    _linkController = TextEditingController(text: _shareLink);
  }

  @override
  void dispose() {
    _linkController.dispose();
    super.dispose();
  }

  List<Titre> get _includedTitles {
    if (_scope == 'a-voir') {
      return widget.titles.where((titre) => !titre.vu).toList();
    }
    if (_scope == 'deja-vu') {
      return widget.titles.where((titre) => titre.vu).toList();
    }
    return widget.titles;
  }

  String get _shareLink {
    final payload = _includedTitles
        .map(
          (titre) => {
            'id': titre.id,
            'title': titre.nom,
            'status': titre.vu ? 'deja-vu' : 'a-voir',
            'rating': titre.note ?? 0,
          },
        )
        .toList();
    final encoded = base64Url
        .encode(utf8.encode(jsonEncode(payload)))
        .replaceAll('=', '');
    final code = encoded.substring(0, min(24, encoded.length));
    return 'https://showflix.app/liste?scope=$_scope&code=$code';
  }

  Future<void> _copyLink() async {
    try {
      await Clipboard.setData(ClipboardData(text: _shareLink));
      if (!mounted) return;
      setState(() => _copied = true);
      await Future<void>.delayed(const Duration(seconds: 2));
      if (mounted) setState(() => _copied = false);
    } catch (_) {
      if (!mounted) return;
      AppSnackBar.show(context, 'Impossible de copier le lien.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: AppPalette.cardSurface(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: palette.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Partager ma liste',
                    style: GoogleFonts.anton(
                      fontSize: 20,
                      height: 24 / 20,
                      color: palette.onSurface,
                    ),
                  ),
                ),
                Tooltip(
                  message: 'Fermer le partage',
                  child: Material(
                    color: palette.surfaceLow,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).pop(),
                      child: const SizedBox(
                        width: 36,
                        height: 36,
                        child: Icon(Icons.close_rounded, size: 20),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Choisissez les titres à inclure dans votre lien de partage pour vos amis.',
              style: GoogleFonts.oswald(
                fontSize: 14,
                height: 20 / 14,
                color: palette.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final (index, option) in const [
                  (0, ('all', 'Tout')),
                  (1, ('a-voir', 'À voir')),
                  (2, ('deja-vu', 'Déjà vus')),
                ]) ...[
                  if (index > 0) const SizedBox(width: 4),
                  Expanded(
                    child: _ShareScopeButton(
                      label: option.$2,
                      selected: _scope == option.$1,
                      onTap: () {
                        setState(() => _scope = option.$1);
                        _linkController.text = _shareLink;
                      },
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Lien de partage',
                  style: GoogleFonts.oswald(
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w600,
                    color: palette.onSurfaceVariant,
                  ),
                ),
                Text(
                  '${_includedTitles.length} titre${_includedTitles.length > 1 ? 's' : ''}',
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
            const SizedBox(height: 4),
            SizedBox(
              height: 44,
              child: TextField(
                readOnly: true,
                controller: _linkController,
                style: GoogleFonts.oswald(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w500,
                  color: palette.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: palette.surfaceLow,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(3),
                    borderSide: BorderSide(color: palette.outlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(3),
                    borderSide: BorderSide(color: palette.outlineVariant),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: FilledButton.icon(
                onPressed: _copyLink,
                icon: Icon(
                  _copied ? Icons.check_rounded : Icons.content_copy_rounded,
                  size: 18,
                ),
                label: Text(_copied ? 'Lien copié !' : 'Copier le lien'),
                style: FilledButton.styleFrom(
                  backgroundColor:
                      Theme.of(context).brightness == Brightness.dark
                      ? palette.primaryContainer
                      : palette.primary,
                  foregroundColor:
                      Theme.of(context).brightness == Brightness.dark
                      ? palette.onPrimaryContainer
                      : palette.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: GoogleFonts.oswald(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareScopeButton extends StatelessWidget {
  const _ShareScopeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return SizedBox(
      height: 40,
      child: Material(
        color: selected ? palette.secondary : palette.surfaceLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(3),
          side: selected
              ? BorderSide.none
              : BorderSide(color: palette.outlineVariant),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(3),
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.oswald(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w600,
                color: selected ? palette.onSecondary : palette.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusTabs extends StatelessWidget {
  const _StatusTabs({required this.seen, required this.onChanged});

  final bool seen;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.outlineVariant)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          _TabButton(
            label: 'À voir',
            icon: Icons.bookmark_border_rounded,
            active: !seen,
            onTap: () => onChanged(false),
          ),
          const SizedBox(width: 24),
          _TabButton(
            label: 'Déjà vus',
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
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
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
          padding: const EdgeInsets.symmetric(vertical: 12),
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
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.oswald(
                  fontSize: 16,
                  height: 20 / 16,
                  fontWeight: FontWeight.w500,
                  color: color,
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
      color: AppPalette.cardSurface(context),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                  Icons.casino,
                  size: 16,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? palette.secondary
                      : palette.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Qu'est-ce qu'on regarde ce soir ?",
                  style: GoogleFonts.oswald(
                    fontSize: 14,
                    height: 18 / 14,
                    fontWeight: FontWeight.w500,
                    color: palette.onSurface,
                  ),
                ),
              ),
              Text(
                '${formatTotalDuration(remaining)} à voir',
                style: GoogleFonts.oswald(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w600,
                  color: palette.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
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
    required this.sort,
    required this.genre,
    required this.onSearch,
    required this.onSort,
    required this.onFilter,
  });

  final TextEditingController controller;
  final TitreQuery query;
  final TitreSort sort;
  final String? genre;
  final ValueChanged<String> onSearch;
  final ValueChanged<TitreSort> onSort;
  final ValueChanged<String> onFilter;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? palette.secondary : palette.primary;
    final activeForeground = isDark ? palette.onSecondary : palette.onPrimary;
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
                fontSize: 14,
                height: 20 / 14,
                color: palette.onSurface,
              ),
              cursorColor: palette.primary,
              textAlignVertical: TextAlignVertical.center,
              decoration: InputDecoration(
                constraints: const BoxConstraints(minHeight: 44, maxHeight: 44),
                hintText: 'Rechercher...',
                hintStyle: GoogleFonts.oswald(
                  fontSize: 14,
                  height: 20 / 14,
                  color: palette.outline,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: palette.onSurfaceVariant,
                ),
                prefixIconConstraints: const BoxConstraints.tightFor(
                  width: 40,
                  height: 44,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                fillColor: AppPalette.cardSurface(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(3),
                  borderSide: BorderSide(color: palette.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(3),
                  borderSide: BorderSide(color: palette.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(3),
                  borderSide: BorderSide(color: palette.primary),
                ),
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
        const SizedBox(width: 4),
        PopupMenuButton<TitreSort>(
          tooltip: 'Trier',
          position: PopupMenuPosition.under,
          offset: const Offset(0, 4),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 224),
          color: palette.surfaceLowest,
          surfaceTintColor: Colors.transparent,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: palette.outlineVariant),
          ),
          onSelected: onSort,
          itemBuilder: (context) => [
            for (final option in TitreSort.values)
              PopupMenuItem<TitreSort>(
                value: option,
                height: 44,
                child: _ChoiceMenuLabel(
                  label: option.label,
                  selected: option == sort,
                ),
              ),
          ],
          child: _SmallSquareButton(
            icon: Icons.swap_vert_rounded,
            active: sort != TitreSort.added,
            activeColor: activeColor,
            activeForeground: activeForeground,
          ),
        ),
        const SizedBox(width: 4),
        PopupMenuButton<String>(
          tooltip: 'Filtrer par genre',
          position: PopupMenuPosition.under,
          offset: const Offset(0, 4),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 208),
          color: palette.surfaceLowest,
          surfaceTintColor: Colors.transparent,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: palette.outlineVariant),
          ),
          onSelected: onFilter,
          itemBuilder: (context) => [
            for (final option in const [
              'Tous',
              'Science-Fiction',
              'Drame',
              'Animation',
              'Comédie',
              'Thriller',
            ])
              PopupMenuItem<String>(
                value: option == 'Tous' ? '' : option,
                height: 44,
                child: _ChoiceMenuLabel(
                  label: option,
                  selected: option == 'Tous' ? genre == null : genre == option,
                ),
              ),
          ],
          child: _SmallSquareButton(
            icon: Icons.tune_rounded,
            active: genre != null,
            activeColor: activeColor,
            activeForeground: activeForeground,
          ),
        ),
      ],
    );
  }
}

class _SmallSquareButton extends StatelessWidget {
  const _SmallSquareButton({
    required this.icon,
    required this.active,
    required this.activeColor,
    required this.activeForeground,
  });

  final IconData icon;
  final bool active;
  final Color activeColor;
  final Color activeForeground;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: active ? activeColor : AppPalette.cardSurface(context),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(
          color: active ? activeColor : palette.outlineVariant,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: 20,
        color: active ? activeForeground : palette.onSurfaceVariant,
      ),
    );
  }
}

class _ChoiceMenuLabel extends StatelessWidget {
  const _ChoiceMenuLabel({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.oswald(
              fontSize: 14,
              height: 18 / 14,
              color: palette.onSurface,
            ),
          ),
        ),
        Icon(
          Icons.check_rounded,
          size: 18,
          color: selected ? palette.primary : Colors.transparent,
        ),
      ],
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: GoogleFonts.oswald(
          fontSize: 14,
          height: 20 / 14,
          color: palette.onSurfaceVariant,
        ),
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
      _episodeController.text = found.episode == null ? '' : '${found.episode}';
      setState(() {
        _type = found!.type;
        _genres = found.genres.toSet();
        _plateforme = kPlatforms.contains(found.plateforme)
            ? found.plateforme
            : 'Autre';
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
      _plateforme = kPlatforms.contains(details.platform)
          ? details.platform
          : 'Autre';
      _realisateurController.text = details.director;
      _acteursController.text = details.actors;
      _synopsisController.text = details.synopsis;
      _saisonController.text = details.saison == null
          ? ''
          : '${details.saison}';
      _episodeController.text = details.episode == null
          ? ''
          : '${details.episode}';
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
      AppSnackBar.show(context, 'Choisissez au moins un genre.', error: true);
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
        final duplicate = await ref
            .read(titreRepositoryProvider)
            .hasDuplicate(
              userId: userId,
              nom: titre.nom,
              annee: titre.annee,
              tmdbId: titre.tmdbId,
            );
        if (duplicate && mounted) {
          final addAnyway = await showConfirmDialog(
            context,
            title: 'Titre déjà présent',
            message: 'Un titre similaire existe déjà dans votre collection. L’ajouter quand même ?',
            confirmLabel: 'Ajouter',
          );
          if (!addAnyway) {
            setState(() => _saving = false);
            return;
          }
        }
        await ref.read(titresProvider.notifier).add(titre);
        if (!mounted) return;
        // Ouvre l'onglet correspondant au statut du nouveau titre et efface
        // recherche/filtres : sans cela, la carte restait invisible tant que
        // l'utilisateur n'avait pas relancé l'application.
        ref.read(titreQueryProvider.notifier).reveal(titre.vu);
        ref.read(listRevealProvider.notifier).reveal();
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
      ),
      body: _buildBody(palette),
      bottomNavigationBar: _ready && _loadError == null
          ? Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
              decoration: BoxDecoration(
                color: palette.background,
                border: Border(top: BorderSide(color: palette.outlineVariant)),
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
              style: GoogleFonts.oswald(fontSize: 14, color: palette.error),
            ),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          _TmdbBanner(onTap: _openTmdbSearch),
          SectionHeader(
            title: 'Affiche',
            padding: const EdgeInsets.only(top: 12, bottom: 6),
          ),
          _PosterPicker(
            imagePath: _imagePath,
            title: _nomController.text,
            downloading: _downloadingPoster,
            onPick: _pickPoster,
            onRemove: () => setState(() => _imagePath = null),
          ),
          const SizedBox(height: 12),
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
          const SizedBox(height: 10),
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
              selectedBackgroundColor: palette.secondary,
              selectedForegroundColor: palette.onSecondary,
              foregroundColor: palette.onSurfaceVariant,
              side: BorderSide(color: palette.outlineVariant),
              textStyle: GoogleFonts.oswald(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (_type == TitreType.serie) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _saisonController,
                    label: 'Saison',
                    hint: '1',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppTextField(
                    controller: _episodeController,
                    label: 'Épisode',
                    hint: '1',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GenreSelector(
                  selected: _genres,
                  label: 'Genre',
                  onChanged: (genres) {
                    setState(() {
                      _genres = genres;
                      _genreError = false;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppTextField(
                  controller: _anneeController,
                  label: 'Année',
                  hint: '2024',
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                  validator: Validators.year,
                ),
              ),
            ],
          ),
          if (_genreError)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Sélectionnez au moins un genre.',
                style: GoogleFonts.oswald(fontSize: 11, color: palette.error),
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _dureeController,
                  label: _type == TitreType.serie
                      ? 'Durée / épisode'
                      : 'Durée (min)',
                  hint: '120',
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                  validator: Validators.duration,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppDropdownField<String>(
                  value: _plateforme,
                  items: kPlatforms,
                  label: 'Plateforme',
                  onChanged: (value) {
                    if (value != null) setState(() => _plateforme = value);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _realisateurController,
                  label: 'Réalisateur',
                  hint: 'Ex. Denis Villeneuve',
                  textInputAction: TextInputAction.next,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppTextField(
                  controller: _acteursController,
                  label: 'Acteurs clés',
                  hint: 'Séparés par des virgules',
                  textInputAction: TextInputAction.next,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller: _synopsisController,
            label: 'Synopsis',
            hint: 'Résumé de l’histoire…',
            maxLines: 3,
            minLines: 2,
            textCapitalization: TextCapitalization.sentences,
          ),
          SectionHeader(
            title: 'Statut',
            padding: const EdgeInsets.only(top: 10, bottom: 6),
          ),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('À voir')),
              ButtonSegment(value: true, label: Text('Déjà vu')),
            ],
            selected: {_vu},
            onSelectionChanged: (selection) {
              setState(() {
                _vu = selection.first;
                if (_vu) _dateVisionnage ??= DateTime.now();
              });
            },
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: palette.secondary,
              selectedForegroundColor: palette.onSecondary,
              foregroundColor: palette.onSurfaceVariant,
              side: BorderSide(color: palette.outlineVariant),
              textStyle: GoogleFonts.oswald(fontSize: 13),
            ),
          ),
          if (_vu) ...[
            const SizedBox(height: 10),
            SectionLabel('Date de visionnage'),
            InkWell(
              onTap: _pickWatchDate,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: palette.surfaceLowest,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: palette.outlineVariant),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatShortDate(_dateVisionnage),
                        style: GoogleFonts.oswald(
                          fontSize: 13.5,
                          color: palette.onSurface,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: palette.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            SectionCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Note sur 5',
                          style: GoogleFonts.oswald(
                            fontSize: 13,
                            color: palette.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        '${formatNote(_note)} / 5',
                        style: GoogleFonts.anton(
                          fontSize: 14,
                          color: palette.star,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  StarRating(
                    value: _note,
                    size: 28,
                    spacing: 8,
                    onChanged: (value) => setState(() => _note = value),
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
      color: palette.surfaceLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: palette.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 17,
                    color: palette.primary,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Remplissage auto',
                      style: GoogleFonts.oswald(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: palette.onSurface,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: palette.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'TMDB · API',
                      style: GoogleFonts.oswald(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: palette.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: palette.surfaceLowest,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: palette.outlineVariant),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 17,
                      color: palette.onSurfaceVariant,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'Rechercher un film ou une série',
                        style: GoogleFonts.oswald(
                          fontSize: 11,
                          color: palette.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 17,
                      color: palette.primary,
                    ),
                  ],
                ),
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
    final hasPoster = imagePath != null && imagePath!.isNotEmpty;
    return GestureDetector(
      onTap: downloading ? null : onPick,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: double.infinity,
          height: 160,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: palette.surfaceLow,
                  border: Border.all(color: palette.outlineVariant),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: hasPoster
                    ? PosterImage(path: imagePath, title: title)
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: palette.surfaceContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 20,
                              color: palette.primary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Ajouter une affiche',
                            style: GoogleFonts.oswald(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: palette.onSurface,
                            ),
                          ),
                          Text(
                            'Visible sur la carte du titre',
                            style: GoogleFonts.oswald(
                              fontSize: 10.5,
                              color: palette.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
              ),
              if (hasPoster)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Material(
                    color: palette.surfaceLowest.withValues(alpha: 0.9),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Retirer l’affiche',
                      onPressed: downloading ? null : onRemove,
                      icon: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: palette.error,
                      ),
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                  ),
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
    _debounce = Timer(const Duration(milliseconds: 450), () => _search(value));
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
      padding: EdgeInsets.fromLTRB(24, 4, 24, 16 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rechercher sur TMDB',
            style: GoogleFonts.anton(fontSize: 25, color: palette.onSurface),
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
            style: GoogleFonts.oswald(fontSize: 14.5, color: palette.onSurface),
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
                        _searching ? 'Recherche en cours…' : 'Tapez au moins deux caractères pour lancer la recherche.',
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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

## `lib/services/supabase_sync_service.dart`

```dart
import 'dart:convert';

import 'package:http/http.dart' show ClientException;
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../data/database/app_database.dart';
import '../data/models/titre.dart';
import '../data/models/user_profile.dart';

class SupabaseSyncService {
  SupabaseSyncService(this._database, this._client);

  final AppDatabase _database;
  final supabase.SupabaseClient? _client;
  final Map<int, Future<void>> _inProgress = {};

  Future<void> syncUser(int localUserId) async {
    final existingSync = _inProgress[localUserId];
    if (existingSync != null) return existingSync;
    final sync = _performSync(localUserId);
    _inProgress[localUserId] = sync;
    try {
      await sync;
    } finally {
      _inProgress.remove(localUserId);
    }
  }

  Future<void> _performSync(int localUserId) async {
    final client = _client;
    if (client == null) return;
    final db = await _database.database;
    final profileRows = await db.query(
      'profiles',
      where: 'id = ?',
      whereArgs: [localUserId],
      limit: 1,
    );
    if (profileRows.isEmpty) return;
    final profile = UserProfile.fromMap(profileRows.first);
    final ownerId = profile.supabaseUserId;
    if (ownerId == null || client.auth.currentUser?.id != ownerId) return;

    try {
      await _flushTombstones(db, client);
      await _syncTitles(db, client, localUserId, ownerId);
      await _syncLists(db, client, localUserId, ownerId);
    } on supabase.AuthRetryableFetchException {
      return;
    } on ClientException {
      return;
    }
  }

  Future<void> recordTombstone({
    required String entity,
    required String? remoteId,
    required int ownerLocalId,
  }) async {
    if (remoteId == null) return;
    final db = await _database.database;
    final owners = await db.query(
      'profiles',
      columns: ['supabase_user_id'],
      where: 'id = ?',
      whereArgs: [ownerLocalId],
      limit: 1,
    );
    if (owners.isEmpty) return;
    final ownerId = owners.first['supabase_user_id'] as String?;
    if (ownerId == null) return;
    await db.insert('sync_tombstones', {
      'entity': entity,
      'remote_id': remoteId,
      'owner_remote_id': ownerId,
      'deleted_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> _flushTombstones(
    Database db,
    supabase.SupabaseClient client,
  ) async {
    final tombstones = await db.query('sync_tombstones', orderBy: 'id ASC');
    for (final tombstone in tombstones) {
      final entity = tombstone['entity'] as String;
      final remoteId = tombstone['remote_id'] as String;
      final deletedAt = tombstone['deleted_at'] as String;
      final ownerId = tombstone['owner_remote_id'] as String;
      final update = client
          .from(entity)
          .update({'deleted_at': deletedAt, 'client_updated_at': deletedAt})
          .eq('id', remoteId);
      if (entity == 'shared_list_items') {
        await update;
      } else {
        await update.eq('owner_id', ownerId);
      }
      await db.delete(
        'sync_tombstones',
        where: 'id = ?',
        whereArgs: [tombstone['id']],
      );
    }
  }

  Future<void> _syncTitles(
    Database db,
    supabase.SupabaseClient client,
    int localUserId,
    String ownerId,
  ) async {
    final remoteRows = await client.from('titles').select();
    final remoteById = {for (final row in remoteRows) row['id'] as String: row};
    final localRows = await db.query(
      'titres',
      where: 'user_id = ?',
      whereArgs: [localUserId],
    );

    for (final local in localRows) {
      final remoteId = local['remote_id'] as String?;
      final modifiedAt = _date(local['modified_at']);
      final remote = remoteId == null ? null : remoteById[remoteId];
      if (remote != null &&
          _date(remote['client_updated_at']).isAfter(modifiedAt)) {
        await _applyRemoteTitle(db, remote, localUserId);
        continue;
      }

      final data = Map<String, Object?>.from(Titre.fromMap(local).toJson());
      final imagePath = data['image_path'] as String?;
      if (imagePath != null &&
          !imagePath.startsWith('http') &&
          !imagePath.startsWith('assets/')) {
        data['image_path'] = null;
      }
      final payload = {
        'id': ?remoteId,
        'owner_id': ownerId,
        'data': data,
        'client_updated_at': modifiedAt.toUtc().toIso8601String(),
        'deleted_at': null,
      };
      if (remoteId == null || remote == null) {
        final created = await client
            .from('titles')
            .insert(payload)
            .select('id')
            .single();
        await db.update(
          'titres',
          {'remote_id': created['id']},
          where: 'id = ?',
          whereArgs: [local['id']],
        );
      } else if (modifiedAt.isAfter(_date(remote['client_updated_at']))) {
        await client.from('titles').update(payload).eq('id', remoteId);
      }
    }

    final refreshed = await client.from('titles').select();
    for (final row in refreshed) {
      final titleOwnerId = row['owner_id'] as String;
      final localOwnerId = await _localProfileId(db, client, titleOwnerId);
      if (localOwnerId == null) continue;
      if (row['deleted_at'] != null) {
        await db.delete(
          'titres',
          where: 'remote_id = ?',
          whereArgs: [row['id']],
        );
      } else {
        await _applyRemoteTitle(db, row, localOwnerId);
      }
    }
  }

  Future<void> _applyRemoteTitle(
    Database db,
    Map<String, dynamic> row,
    int localUserId,
  ) async {
    if (row['deleted_at'] != null) {
      await db.delete('titres', where: 'remote_id = ?', whereArgs: [row['id']]);
      return;
    }
    final data = row['data'];
    if (data is! Map) {
      throw const FormatException('Données de titre Supabase invalides.');
    }
    final title = Titre.fromJson(Map<String, Object?>.from(data)).copyWith(
      userId: localUserId,
      imagePath: _usableImagePath(data['image_path'] as String?),
    );
    final existing = await db.query(
      'titres',
      where: 'remote_id = ?',
      whereArgs: [row['id']],
      limit: 1,
    );
    final values = title.toMap()
      ..remove('id')
      ..['remote_id'] = row['id']
      ..['modified_at'] = _date(row['client_updated_at']).toIso8601String();
    if (existing.isEmpty) {
      await db.insert('titres', values);
    } else {
      await db.update(
        'titres',
        values,
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }
  }

  Future<void> _syncLists(
    Database db,
    supabase.SupabaseClient client,
    int localUserId,
    String ownerId,
  ) async {
    final remoteRows = await client.from('shared_lists').select();
    final remoteById = {for (final row in remoteRows) row['id'] as String: row};
    final localRows = await db.query(
      'shared_lists',
      where: 'owner_id = ?',
      whereArgs: [localUserId],
    );
    for (final local in localRows) {
      final remoteId = local['remote_id'] as String?;
      final modifiedAt = _date(local['modified_at']);
      final remote = remoteId == null ? null : remoteById[remoteId];
      if (remote != null &&
          _date(remote['client_updated_at']).isAfter(modifiedAt)) {
        await _applyRemoteList(db, remote, localUserId);
      } else {
        final payload = {
          'id': ?remoteId,
          'owner_id': ownerId,
          'name': local['nom'],
          'description': local['description'],
          'is_public': local['is_public'] == 1,
          'client_updated_at': modifiedAt.toUtc().toIso8601String(),
          'deleted_at': null,
        };
        if (remoteId == null || remote == null) {
          final created = await client
              .from('shared_lists')
              .insert(payload)
              .select('id, share_token')
              .single();
          await db.update(
            'shared_lists',
            {'remote_id': created['id'], 'share_token': created['share_token']},
            where: 'id = ?',
            whereArgs: [local['id']],
          );
        } else if (modifiedAt.isAfter(_date(remote['client_updated_at']))) {
          await client.from('shared_lists').update(payload).eq('id', remoteId);
        }
      }
    }

    final refreshedLists = await client.from('shared_lists').select();
    for (final row in refreshedLists) {
      final listOwnerId = row['owner_id'] as String;
      final localOwnerId = await _localProfileId(db, client, listOwnerId);
      if (localOwnerId == null) continue;
      if (row['deleted_at'] != null) {
        await db.delete(
          'shared_lists',
          where: 'remote_id = ?',
          whereArgs: [row['id']],
        );
      } else {
        await _applyRemoteList(db, row, localOwnerId);
      }
    }

    final remoteItems = await client.from('shared_list_items').select();
    final localItems = await db.rawQuery(
      '''SELECT i.*, l.owner_id AS local_owner_id, l.remote_id AS remote_list_id
         FROM shared_list_items i
         INNER JOIN shared_lists l ON l.id = i.list_id
         WHERE l.owner_id = ?''',
      [localUserId],
    );
    final remoteItemsById = {
      for (final row in remoteItems) row['id'] as String: row,
    };
    for (final local in localItems) {
      final remoteId = local['remote_id'] as String?;
      final modifiedAt = _date(local['modified_at']);
      final remote = remoteId == null ? null : remoteItemsById[remoteId];
      if (remote != null &&
          _date(remote['client_updated_at']).isAfter(modifiedAt)) {
        await _applyRemoteItem(db, remote);
        continue;
      }
      final remoteListId = local['remote_list_id'] as String?;
      if (remoteListId == null) continue;
      final data = _cleanSnapshot(local['data'] as String);
      final payload = {
        'id': ?remoteId,
        'list_id': remoteListId,
        'data': data,
        'added_at': local['added_at'],
        'client_updated_at': modifiedAt.toUtc().toIso8601String(),
        'deleted_at': null,
      };
      if (remoteId == null || remote == null) {
        final created = await client
            .from('shared_list_items')
            .insert(payload)
            .select('id')
            .single();
        await db.update(
          'shared_list_items',
          {'remote_id': created['id']},
          where: 'id = ?',
          whereArgs: [local['id']],
        );
      } else if (modifiedAt.isAfter(_date(remote['client_updated_at']))) {
        await client
            .from('shared_list_items')
            .update(payload)
            .eq('id', remoteId);
      }
    }

    final refreshedItems = await client.from('shared_list_items').select();
    for (final row in refreshedItems) {
      if (row['deleted_at'] != null) {
        await db.delete(
          'shared_list_items',
          where: 'remote_id = ?',
          whereArgs: [row['id']],
        );
      } else {
        await _applyRemoteItem(db, row);
      }
    }
  }

  Future<void> _applyRemoteList(
    Database db,
    Map<String, dynamic> row,
    int localOwnerId,
  ) async {
    if (row['deleted_at'] != null) {
      await db.delete(
        'shared_lists',
        where: 'remote_id = ?',
        whereArgs: [row['id']],
      );
      return;
    }
    final values = {
      'owner_id': localOwnerId,
      'nom': row['name'],
      'description': row['description'] ?? '',
      'is_public': row['is_public'] == true ? 1 : 0,
      'created_at': row['created_at'],
      'remote_id': row['id'],
      'share_token': row['share_token'],
      'modified_at': _date(row['client_updated_at']).toIso8601String(),
    };
    final existing = await db.query(
      'shared_lists',
      where: 'remote_id = ?',
      whereArgs: [row['id']],
      limit: 1,
    );
    if (existing.isEmpty) {
      await db.insert('shared_lists', values);
    } else {
      await db.update(
        'shared_lists',
        values,
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }
  }

  Future<void> _applyRemoteItem(Database db, Map<String, dynamic> row) async {
    if (row['deleted_at'] != null) {
      await db.delete(
        'shared_list_items',
        where: 'remote_id = ?',
        whereArgs: [row['id']],
      );
      return;
    }
    final localLists = await db.query(
      'shared_lists',
      where: 'remote_id = ?',
      whereArgs: [row['list_id']],
      limit: 1,
    );
    if (localLists.isEmpty) return;
    final snapshot = row['data'];
    if (snapshot is! Map) {
      throw const FormatException('Élément de liste Supabase invalide.');
    }
    final value = jsonEncode(_cleanSnapshotMap(snapshot));
    final values = {
      'list_id': localLists.first['id'],
      'data': value,
      'added_at': row['added_at'] ?? row['client_updated_at'],
      'remote_id': row['id'],
      'modified_at': _date(row['client_updated_at']).toIso8601String(),
    };
    final existing = await db.query(
      'shared_list_items',
      where: 'remote_id = ?',
      whereArgs: [row['id']],
      limit: 1,
    );
    if (existing.isEmpty) {
      await db.insert('shared_list_items', values);
    } else {
      await db.update(
        'shared_list_items',
        values,
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }
  }

  Future<int?> _localProfileId(
    Database db,
    supabase.SupabaseClient client,
    String remoteUserId,
  ) async {
    final local = await db.query(
      'profiles',
      columns: ['id'],
      where: 'supabase_user_id = ?',
      whereArgs: [remoteUserId],
      limit: 1,
    );
    if (local.isNotEmpty) return local.first['id'] as int;
    final row = await client
        .from('profiles')
        .select()
        .eq('id', remoteUserId)
        .maybeSingle();
    if (row == null) return null;
    final duplicate = await db.query(
      'profiles',
      where: 'pseudo = ? COLLATE NOCASE',
      whereArgs: [row['pseudo']],
      limit: 1,
    );
    if (duplicate.isNotEmpty) {
      final localId = duplicate.first['id'] as int;
      final existingRemoteId = duplicate.first['supabase_user_id'] as String?;
      if (existingRemoteId == null) {
        await db.update(
          'profiles',
          {'supabase_user_id': remoteUserId},
          where: 'id = ?',
          whereArgs: [localId],
        );
        return localId;
      }
      return existingRemoteId == remoteUserId ? localId : null;
    }
    final profile = UserProfile(
      supabaseUserId: remoteUserId,
      pseudo: row['pseudo'] as String,
      passwordHash: '',
      passwordSalt: '',
      avatar: _usableAvatar(row['avatar'] as String?),
      bio: row['bio'] as String? ?? '',
      isPublic: row['is_public'] as bool? ?? true,
      createdAt: _date(row['created_at']),
    );
    try {
      return await db.insert('profiles', profile.toMap());
    } on DatabaseException catch (error) {
      if (!error.isUniqueConstraintError()) rethrow;
      rethrow;
    }
  }

  Map<String, Object?> _cleanSnapshot(String value) {
    final decoded = jsonDecode(value);
    if (decoded is! Map) {
      throw const FormatException('Élément local de liste invalide.');
    }
    return _cleanSnapshotMap(decoded);
  }

  Map<String, Object?> _cleanSnapshotMap(Map value) {
    final snapshot = Map<String, Object?>.from(value);
    final imagePath = snapshot['image_path'] as String?;
    if (imagePath != null &&
        !imagePath.startsWith('http') &&
        !imagePath.startsWith('assets/')) {
      snapshot['image_path'] = null;
    }
    return snapshot;
  }

  String? _usableImagePath(String? path) {
    if (path == null || path.startsWith('http') || path.startsWith('assets/')) {
      return path;
    }
    return null;
  }

  String? _usableAvatar(String? path) => _usableImagePath(path);

  DateTime _date(Object? value) {
    return DateTime.tryParse(value as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);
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
    final verticalPadding = ((height - 24) / 2).clamp(0.0, 14.0);
    final button = SizedBox(
      height: height,
      width: expand ? double.infinity : null,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          minimumSize: Size(0, height),
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: verticalPadding,
          ),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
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
    final verticalPadding = ((height - 24) / 2).clamp(0.0, 14.0);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: Size(0, height),
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: verticalPadding,
          ),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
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
  const FieldLabel(
    this.label, {
    super.key,
    this.required = false,
    this.color,
    this.bottomSpacing = 8,
  });

  final String label;
  final bool required;
  final Color? color;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.oswald(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color ?? palette.onSurfaceVariant,
            ),
          ),
          if (required)
            Text(
              ' *',
              style: GoogleFonts.oswald(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: BrandColors.pink,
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
    this.autofillHints,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.textCapitalization = TextCapitalization.sentences,
    this.autofocus = false,
    this.focusNode,
    this.fillColor,
    this.contentPadding,
    this.textStyle,
    this.labelColor,
    this.labelGap = 8,
    this.underline = false,
    this.hintFontSize,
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
  final Iterable<String>? autofillHints;
  final bool autocorrect;
  final bool enableSuggestions;
  final TextCapitalization textCapitalization;
  final bool autofocus;
  final FocusNode? focusNode;
  final Color? fillColor;
  final EdgeInsets? contentPadding;
  final TextStyle? textStyle;
  final Color? labelColor;
  final double labelGap;
  final bool underline;
  final double? hintFontSize;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          FieldLabel(label!, color: labelColor, bottomSpacing: labelGap),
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
          autofillHints: autofillHints,
          autocorrect: autocorrect,
          enableSuggestions: enableSuggestions,
          textCapitalization: textCapitalization,
          autofocus: autofocus,
          focusNode: focusNode,
          style:
              textStyle ??
              GoogleFonts.oswald(fontSize: 15, color: palette.onSurface),
          decoration: InputDecoration(
            hintText: hint,
            isDense: underline,
            suffixIconConstraints: underline
                ? const BoxConstraints.tightFor(width: 36, height: 36)
                : null,
            hintStyle: hintFontSize == null
                ? null
                : GoogleFonts.oswald(
                    fontSize: hintFontSize,
                    color: palette.outline,
                  ),
            prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 20),
            suffixIcon: suffix,
            filled: underline ? false : null,
            fillColor: underline ? Colors.transparent : fillColor,
            contentPadding: contentPadding,
            border: underline
                ? UnderlineInputBorder(
                    borderSide: BorderSide(color: palette.outlineVariant),
                  )
                : null,
            enabledBorder: underline
                ? UnderlineInputBorder(
                    borderSide: BorderSide(color: palette.outlineVariant),
                  )
                : null,
            focusedBorder: underline
                ? UnderlineInputBorder(
                    borderSide: BorderSide(color: palette.primary),
                  )
                : null,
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
                  (isDark ? Colors.black : Colors.white).withValues(
                    alpha: isDark ? 0.42 : 0.28,
                  ),
                  (isDark ? Colors.black : Colors.white).withValues(
                    alpha: isDark ? 0.18 : 0.10,
                  ),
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
    this.compact = false,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 4 : 2),
        child: Row(
          children: [
            SizedBox(
              width: compact ? 16 : 24,
              height: compact ? 16 : 24,
              child: Checkbox(
                value: value,
                onChanged: (next) => onChanged(next ?? false),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ),
            SizedBox(width: compact ? 8 : 10),
            Expanded(
              child: Text(
                'Se souvenir de moi',
                style: GoogleFonts.oswald(
                  fontSize: compact ? 14 : 13.5,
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
              fontSize: 12,
              fontWeight: FontWeight.w600,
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
    this.compact = false,
  });

  final String title;
  final String? trailing;
  final VoidCallback? onTrailingTap;
  final EdgeInsets padding;
  final bool compact;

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
              style: compact
                  ? GoogleFonts.oswald(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.secondary,
                    )
                  : GoogleFonts.anton(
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
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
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
        color: AppPalette.cardSurface(context),
        borderRadius: BorderRadius.circular(12),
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
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: AppPalette.cardSurface(context),
        borderRadius: BorderRadius.circular(12),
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
                    fontSize: compact ? 12 : 14,
                    fontWeight: FontWeight.w500,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ),
              Icon(icon, size: compact ? 15 : 17, color: accent),
            ],
          ),
          SizedBox(height: compact ? 6 : 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.anton(
              fontSize: compact ? 24 : 28,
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
              fontSize: compact ? 12 : 14,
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
```

## `test/app_buttons_test.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:showflix/core/app_theme.dart';
import 'package:showflix/widgets/app_buttons.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('compact action buttons keep their labels within the button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 164,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PrimaryActionButton(
                    label: 'Avatar',
                    icon: Icons.photo_camera_outlined,
                    height: 40,
                    onPressed: () {},
                  ),
                  SecondaryActionButton(
                    label: 'Partager',
                    icon: Icons.ios_share_rounded,
                    height: 40,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final primaryRect = tester.getRect(find.byType(ElevatedButton));
    final primaryLabelRect = tester.getRect(find.text('Avatar'));
    final secondaryRect = tester.getRect(find.byType(OutlinedButton));
    final secondaryLabelRect = tester.getRect(find.text('Partager'));
    final primaryStyle = tester
        .widget<ElevatedButton>(find.byType(ElevatedButton))
        .style!;
    final secondaryStyle = tester
        .widget<OutlinedButton>(find.byType(OutlinedButton))
        .style!;

    expect(primaryRect.height, 40);
    expect(primaryStyle.padding!.resolve({})!.vertical, lessThanOrEqualTo(16));
    expect(primaryLabelRect.top, greaterThanOrEqualTo(primaryRect.top));
    expect(primaryLabelRect.bottom, lessThanOrEqualTo(primaryRect.bottom));
    expect(secondaryRect.height, 40);
    expect(
      secondaryStyle.padding!.resolve({})!.vertical,
      lessThanOrEqualTo(16),
    );
    expect(secondaryLabelRect.top, greaterThanOrEqualTo(secondaryRect.top));
    expect(secondaryLabelRect.bottom, lessThanOrEqualTo(secondaryRect.bottom));
    expect(tester.takeException(), isNull);
  });
}
```

## `test/avatar_picker_screen_test.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:showflix/core/app_theme.dart';
import 'package:showflix/screens/auth/avatar_picker_screen.dart';
import 'package:showflix/widgets/avatar_view.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'avatar selection updates the preview and list action continues',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = GoRouter(
        initialLocation: '/avatar',
        routes: [
          GoRoute(
            path: '/avatar',
            builder: (context, state) =>
                const AvatarPickerScreen(source: 'signup'),
          ),
          GoRoute(
            path: '/accueil',
            builder: (context, state) => const Scaffold(body: Text('Ma liste')),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            routerConfig: router,
          ),
        ),
      );

      expect(find.text('Choisissez votre avatar'), findsOneWidget);
      expect(find.byTooltip('Avatar Néon Violet'), findsOneWidget);
      expect(find.byTooltip('Avatar Musique & Ciné'), findsOneWidget);
      expect(find.byTooltip('Avatar Chat Cinéphile'), findsOneWidget);
      expect(find.byTooltip('Avatar Astronaute'), findsOneWidget);
      expect(find.byTooltip('Avatar Réalisateur'), findsOneWidget);
      expect(find.byTooltip('Avatar Robot Popcorn'), findsOneWidget);

      final previewFinder = find.byKey(
        const ValueKey('selected-avatar-preview'),
      );
      expect(
        tester.widget<AvatarView>(previewFinder).avatar,
        'assets/avatars/avatar_4.png',
      );

      await tester.tap(find.byTooltip('Avatar Astronaute'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<AvatarView>(previewFinder).avatar,
        'assets/avatars/avatar_3.png',
      );

      await tester.tap(find.text('Accéder à ma liste'));
      await tester.pumpAndSettle();
      expect(find.text('Ma liste'), findsOneWidget);
    },
  );
}
```

## `test/login_screen_test.dart`

```dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:showflix/core/app_router.dart';
import 'package:showflix/core/app_theme.dart';
import 'package:showflix/data/models/app_settings.dart';
import 'package:showflix/data/models/titre.dart';
import 'package:showflix/data/models/user_profile.dart';
import 'package:showflix/providers/app_providers.dart';
import 'package:showflix/providers/auth_provider.dart';
import 'package:showflix/providers/settings_provider.dart';
import 'package:showflix/providers/titres_provider.dart';
import 'package:showflix/screens/auth/login_transition_screen.dart';
import 'package:showflix/screens/auth/login_screen.dart';
import 'package:showflix/screens/titles/titles_list_screen.dart';
import 'package:showflix/widgets/avatar_view.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('shows the profile loading transition before opening the home', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final profile = UserProfile(
      id: 1,
      pseudo: 'Camille',
      passwordHash: 'hash',
      passwordSalt: 'salt',
      avatar: 'assets/avatars/avatar_1.png',
      createdAt: DateTime(2026),
    );
    final loginCompleter = Completer<void>();
    final container = ProviderContainer(
      overrides: [
        authProvider.overrideWith(() => _TestAuthNotifier(loginCompleter)),
        profilesProvider.overrideWith((ref) async => [profile]),
        settingsProvider.overrideWith(_TestSettingsNotifier.new),
        titresProvider.overrideWith(_EmptyTitresNotifier.new),
      ],
    );
    final router = container.read(routerProvider);
    addTearDown(() {
      router.dispose();
      container.dispose();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AvatarView).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'secret');
    await tester.ensureVisible(find.text('Se connecter'));
    await tester.tap(find.text('Se connecter'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(router.state.matchedLocation, '/connexion');
    expect(find.byType(LoginTransitionScreen), findsOneWidget);
    expect(find.byType(AvatarView), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    loginCompleter.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(router.state.matchedLocation, '/accueil');
    expect(find.byType(LoginTransitionScreen), findsNothing);
    expect(find.byType(TitlesListScreen), findsOneWidget);
  });

  testWidgets('profile tile displays the saved avatar asset', (tester) async {
    final profile = UserProfile(
      id: 1,
      pseudo: 'Scarlett',
      passwordHash: '',
      passwordSalt: '',
      avatar: 'assets/avatars/avatar_4.png',
      createdAt: DateTime(2026),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Center(
            child: ProfileChoiceTile(profile: profile, width: 96, onTap: () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as AssetImage).assetName,
      'assets/avatars/avatar_4.png',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('offers pseudonym login for an account on another device', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith((ref) async => const []),
        settingsProvider.overrideWith(_TestSettingsNotifier.new),
        titresProvider.overrideWith(_EmptyTitresNotifier.new),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.light(), home: const LoginScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final remoteLoginButton = find.text(
      'J’ai déjà un compte sur un autre appareil',
    );
    await tester.ensureVisible(remoteLoginButton);
    await tester.tap(remoteLoginButton);
    await tester.pumpAndSettle();

    expect(find.text('Connexion multi-appareils'), findsOneWidget);
    expect(find.text('Pseudonyme'), findsOneWidget);
    expect(find.text('Mot de passe'), findsOneWidget);
  });
}

class _TestAuthNotifier extends AuthNotifier {
  _TestAuthNotifier(this.loginCompleter);

  final Completer<void> loginCompleter;

  @override
  UserProfile? build() => null;

  @override
  Future<UserProfile> login({
    required UserProfile profile,
    required String password,
    required bool rememberMe,
  }) async {
    await loginCompleter.future;
    state = profile;
    return profile;
  }
}

class _TestSettingsNotifier extends SettingsNotifier {
  @override
  AppSettings build() => const AppSettings();

  @override
  Future<void> applyFromProfile(UserProfile profile) async {}
}

class _EmptyTitresNotifier extends TitresNotifier {
  @override
  Future<List<Titre>> build() async => const [];
}
```

## `test/register_screen_test.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:showflix/core/app_theme.dart';
import 'package:showflix/core/app_router.dart';
import 'package:showflix/data/database/app_database.dart';
import 'package:showflix/data/models/titre.dart';
import 'package:showflix/data/models/user_profile.dart';
import 'package:showflix/data/repositories/auth_repository.dart';
import 'package:showflix/providers/app_providers.dart';
import 'package:showflix/providers/titres_provider.dart';
import 'package:showflix/screens/auth/register_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('signup toggles password visibility and reports invalid fields', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/register',
      routes: [
        GoRoute(
          path: '/register',
          builder: (context, state) => const SignupScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const Scaffold(body: Text('Connexion')),
        ),
        GoRoute(
          path: '/avatar',
          builder: (context, state) => const Scaffold(body: Text('Avatar')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          routerConfig: router,
        ),
      ),
    );

    expect(find.text('Créer un compte'), findsOneWidget);
    final passwordField = find.byType(TextField).last;
    expect(tester.widget<TextField>(passwordField).obscureText, isTrue);

    await tester.tap(find.byTooltip('Afficher le mot de passe'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(passwordField).obscureText, isFalse);

    await tester.ensureVisible(find.text('Commencer sur ShowFlix'));
    await tester.tap(find.text('Commencer sur ShowFlix'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Complétez tous les champs (mot de passe de 6 caractères minimum).',
      ),
      findsOneWidget,
    );
  });

  testWidgets('successful signup opens avatar selection before the list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        authRepositoryProvider.overrideWithValue(_TestAuthRepository()),
        titresProvider.overrideWith(_TestTitresNotifier.new),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    router.go('/register');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Erza');
    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.tap(find.text('Commencer sur ShowFlix'));
    await tester.pumpAndSettle();

    expect(find.text('Choisissez votre avatar'), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/avatar');
  });
}

class _TestAuthRepository extends AuthRepository {
  _TestAuthRepository() : super(AppDatabase.instance);

  @override
  Future<UserProfile> register({
    required String pseudo,
    required String password,
    required bool rememberMe,
    bool darkMode = true,
  }) async {
    return UserProfile(
      id: 1,
      pseudo: pseudo,
      passwordHash: 'hash',
      passwordSalt: 'salt',
      rememberMe: rememberMe,
      darkMode: darkMode,
      createdAt: DateTime(2026),
    );
  }
}

class _TestTitresNotifier extends TitresNotifier {
  @override
  Future<List<Titre>> build() async => const [];
}
```

## `test/titles_list_screen_test.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:showflix/core/app_palette.dart';
import 'package:showflix/core/app_theme.dart';
import 'package:showflix/data/models/titre.dart';
import 'package:showflix/providers/titres_provider.dart';
import 'package:showflix/screens/titles/titles_list_screen.dart';
import 'package:showflix/widgets/titre_card.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('filters, search, sharing, and roulette use the current list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [titresProvider.overrideWith(_FixtureTitresNotifier.new)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          home: const TitlesListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 titres'), findsOneWidget);
    expect(find.text('Severance'), findsOneWidget);
    expect(find.text('2h 36m à voir'), findsOneWidget);
    expect(tester.getSize(find.byType(TextField).first).height, 44);

    await tester.tap(find.byTooltip('Filtrer par genre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Science-Fiction').last);
    await tester.pumpAndSettle();

    expect(find.text('1 titre'), findsOneWidget);
    expect(find.text('Severance'), findsOneWidget);
    expect(find.text('Past Lives'), findsNothing);

    await tester.tap(find.byTooltip('Filtrer par genre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tous').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'past');
    await tester.pumpAndSettle();
    expect(find.text('Past Lives'), findsOneWidget);
    expect(find.text('Severance'), findsNothing);

    await tester.tap(find.byTooltip('Partager ma liste'));
    await tester.pumpAndSettle();
    expect(find.text('Partager ma liste'), findsOneWidget);
    expect(find.text('3 titres'), findsOneWidget);
    await tester.tap(find.text('À voir').last);
    await tester.pumpAndSettle();
    expect(find.text('2 titres'), findsOneWidget);

    await tester.tap(find.byTooltip('Fermer le partage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Qu'est-ce qu'on regarde ce soir ?"));
    await tester.pumpAndSettle();
    expect(find.text('Suggestion de ce soir'), findsOneWidget);
    expect(find.text('Relancer'), findsOneWidget);
    expect(find.text('Voir la fiche'), findsOneWidget);
  });

  testWidgets('roulette opens the selected title after closing its dialog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/accueil',
      routes: [
        ShellRoute(
          builder: (context, state, child) => Scaffold(body: child),
          routes: [
            GoRoute(
              path: '/accueil',
              builder: (context, state) => const TitlesListScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/titre/:id',
          builder: (context, state) => Scaffold(
            body: Center(
              child: Text('Fiche titre ${state.pathParameters['id']}'),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [titresProvider.overrideWith(_FixtureTitresNotifier.new)],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text("Qu'est-ce qu'on regarde ce soir ?"));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voir la fiche'));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text && widget.data?.startsWith('Fiche titre ') == true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('starts with an empty title list', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [titresProvider.overrideWith(_EmptyTitresNotifier.new)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const TitlesListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0 titre'), findsOneWidget);
    expect(find.text('0m à voir'), findsOneWidget);
    expect(
      find.text('Aucun titre dans ce genre pour le moment.'),
      findsOneWidget,
    );
    expect(find.byType(TitreCard), findsNothing);
  });

  testWidgets('list cards use the dark theme container surface', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [titresProvider.overrideWith(_FixtureTitresNotifier.new)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: const TitlesListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final card = find.byType(TitreCard).first;
    final cardSurface = tester.widget<Material>(
      find.descendant(of: card, matching: find.byType(Material)).first,
    );
    expect(cardSurface.color, AppPalette.dark.surfaceLow);
    expect(find.text('2h 36m à voir'), findsOneWidget);
  });
}

class _FixtureTitresNotifier extends TitresNotifier {
  @override
  Future<List<Titre>> build() async => [
    Titre(
      id: 1,
      userId: 1,
      nom: 'Severance',
      type: TitreType.serie,
      genres: const ['Science-Fiction'],
      annee: 2022,
      duree: 50,
      plateforme: 'Apple TV+',
      dateAjout: DateTime(2026, 1, 1),
    ),
    Titre(
      id: 2,
      userId: 1,
      nom: 'Past Lives',
      type: TitreType.film,
      genres: const ['Drame'],
      annee: 2023,
      duree: 106,
      plateforme: 'Canal+',
      dateAjout: DateTime(2026, 1, 2),
    ),
    Titre(
      id: 3,
      userId: 1,
      nom: 'Dune : Deuxième Partie',
      type: TitreType.film,
      genres: const ['Science-Fiction'],
      annee: 2024,
      duree: 166,
      plateforme: 'Canal+',
      vu: true,
      note: 5,
      dateAjout: DateTime(2026, 1, 3),
    ),
  ];
}

class _EmptyTitresNotifier extends TitresNotifier {
  @override
  Future<List<Titre>> build() async => const [];
}
```

## `test/titres_provider_test.dart`

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:showflix/data/models/titre.dart';
import 'package:showflix/data/models/user_profile.dart';
import 'package:showflix/data/repositories/titre_repository.dart';
import 'package:showflix/providers/app_providers.dart';
import 'package:showflix/providers/auth_provider.dart';
import 'package:showflix/providers/titres_provider.dart';

void main() {
  test(
    'adding a title without a poster updates the list immediately',
    () async {
      final repository = _TitreRepository();
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith(_AuthenticatedNotifier.new),
          titreRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container.read(titresProvider.future);
      final titre = Titre(
        userId: 1,
        nom: 'Sans affiche',
        type: TitreType.film,
        genres: const ['Drame'],
        annee: 2026,
        duree: 90,
        plateforme: 'Autre',
        dateAjout: DateTime(2026),
      );

      await container.read(titresProvider.notifier).add(titre);

      final titles = container.read(titresProvider).requireValue;
      expect(titles.single.nom, 'Sans affiche');
      expect(titles.single.imagePath, isNull);
      expect(repository.getAllCalls, 1);
    },
  );
}

class _AuthenticatedNotifier extends AuthNotifier {
  @override
  UserProfile? build() => UserProfile(
    id: 1,
    pseudo: 'Test',
    passwordHash: 'hash',
    passwordSalt: 'salt',
    createdAt: DateTime(2026),
  );
}

class _TitreRepository implements TitreRepository {
  int getAllCalls = 0;

  @override
  Future<List<Titre>> getAll(int userId) async {
    getAllCalls++;
    return const [];
  }

  @override
  Future<Titre> insert(Titre titre) async => titre.copyWith(id: 1);

  @override
  Future<Titre?> getById(int id, int userId) async => null;

  @override
  Future<void> update(Titre titre) async {}

  @override
  Future<void> delete(int id, int userId) async {}

  @override
  Future<bool> hasDuplicate({
    required int userId,
    required String nom,
    required int annee,
    int? tmdbId,
  }) async => false;

  @override
  Future<bool> importTitre(Titre source, int userId) async => false;

  @override
  Future<void> deleteAllForUser(int userId) async {}
}
```

## `test/widget_test.dart`

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    expect(formatDuration(120), '2h 00m');
    expect(formatDuration(135), '2h 15m');
    expect(formatTotalDuration(0), '0m');
    expect(formatTotalDuration(5), '5m');
    expect(formatTotalDuration(466), '7h 46m');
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
      const TitreQuery(sort: TitreSort.year, genres: {'Drame'}, search: 'bat'),
    );
    expect(filtered.single.nom, 'Batman');
  });

  test('révéler un titre ajouté réinitialise recherche et filtres', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final queryNotifier = container.read(titreQueryProvider.notifier);
    queryNotifier.setSearch('dune');
    queryNotifier.toggleGenre('Drame');
    queryNotifier.setSeen(false);

    queryNotifier.reveal(true);

    final query = container.read(titreQueryProvider);
    expect(query.seen, isTrue);
    expect(query.search, isEmpty);
    expect(query.genres, isEmpty);

    final before = container.read(listRevealProvider);
    container.read(listRevealProvider.notifier).reveal();
    expect(container.read(listRevealProvider), before + 1);
  });
}
```

