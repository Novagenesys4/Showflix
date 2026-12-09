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
