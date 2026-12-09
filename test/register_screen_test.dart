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
