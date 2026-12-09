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
