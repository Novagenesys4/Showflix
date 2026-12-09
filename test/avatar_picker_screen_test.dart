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
