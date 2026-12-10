import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_router.dart';
import 'core/app_theme.dart';
import 'providers/app_providers.dart';
import 'providers/auth_provider.dart';
import 'providers/friendship_realtime_provider.dart';
import 'providers/notifications_provider.dart';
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
  Timer? _syncTimer;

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
    // Filet de sécurité si le temps réel Supabase n'est pas activé : les
    // demandes d'ami et les notifications arrivent au plus tard toutes les 45 s.
    _syncTimer = Timer.periodic(const Duration(seconds: 45), (_) {
      final userId = ref.read(authProvider)?.id;
      if (userId == null) return;
      unawaited(_syncSocial(userId));
    });
  }

  @override
  void dispose() {
    unawaited(_connectivitySubscription?.cancel());
    _syncTimer?.cancel();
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
    final user = ref.read(authProvider);
    final userId = user?.id;
    if (userId == null) return;
    // Repousse uniquement les réglages modifiés hors ligne (bio, avatar,
    // visibilité), pour ne pas écraser un changement fait ailleurs.
    if (user != null) {
      await ref.read(authRepositoryProvider).pushPendingSettings(user);
    }
    await _syncSocial(userId);
    await ref.read(supabaseSyncServiceProvider).syncUser(userId);
    ref
      ..invalidate(titresProvider)
      ..invalidate(mySharedListsProvider)
      ..invalidate(sharedWithMeProvider);
  }

  /// Rafraîchit uniquement les amitiés et les notifications.
  ///
  /// Utilisé par le minuteur de secours et par la synchronisation complète.
  Future<void> _syncSocial(int userId) async {
    try {
      await ref.read(friendRepositoryProvider).syncRemote(userId);
      await ref
          .read(notificationRepositoryProvider)
          .syncFriendNotifications(userId);
    } catch (_) {
      // Hors ligne : les données en cache restent affichées.
    }
    ref
      ..invalidate(friendsProvider)
      ..invalidate(friendRequestsProvider)
      ..invalidate(friendSuggestionsProvider)
      ..invalidate(notificationsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(routerProvider);
    ref.watch(friendshipRealtimeProvider);

    // Dès qu'un profil se connecte, on récupère ses demandes d'ami en attente
    // afin d'afficher la pastille de notifications sans attendre un redémarrage.
    ref.listen(authProvider, (previous, next) {
      if (previous?.id != next?.id && next?.id != null) {
        _syncWhenConnected();
      }
    });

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
