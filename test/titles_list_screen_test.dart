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
