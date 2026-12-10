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
import '../../widgets/notification_bell.dart';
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
                      const NotificationBell(),
                      const SizedBox(width: 8),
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
