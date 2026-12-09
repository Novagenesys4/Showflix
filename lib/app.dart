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
