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
