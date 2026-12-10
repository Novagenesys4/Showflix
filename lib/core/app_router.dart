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
import '../screens/notifications/notifications_screen.dart';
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
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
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
