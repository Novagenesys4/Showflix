import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/formatters.dart';
import '../../data/models/shared_list.dart';
import '../../data/models/titre.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/social_providers.dart';
import '../../providers/titres_provider.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/poster_image.dart';
import '../../widgets/section_header.dart';
import '../../widgets/star_rating.dart';

class FriendProfileScreen extends ConsumerWidget {
  const FriendProfileScreen({super.key, required this.friendId});

  final int friendId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final profileAsync = ref.watch(friendProfileProvider(friendId));

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Profil ami'),
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Profil introuvable',
          message: 'Ce profil n’existe plus sur cet appareil.',
          actionLabel: 'Retour',
          actionIcon: Icons.arrow_back_rounded,
          onAction: () => context.pop(),
        ),
        data: (data) {
          if (data == null) {
            return EmptyState(
              icon: Icons.person_off_outlined,
              title: 'Profil introuvable',
              message: 'Ce profil n’existe plus sur cet appareil.',
              actionLabel: 'Retour',
              actionIcon: Icons.arrow_back_rounded,
              onAction: () => context.pop(),
            );
          }
          return _FriendBody(data: data);
        },
      ),
    );
  }
}

class _FriendBody extends ConsumerWidget {
  const _FriendBody({required this.data});

  final FriendProfileData data;

  int get friendId => data.profile.id ?? 0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final profile = data.profile;
    final titles = data.titles;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
      children: [
        Center(
          child: Column(
            children: [
              AvatarView(
                avatar: profile.avatar,
                fallbackText: profile.pseudo,
                size: 92,
                radius: 46,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      profile.pseudo,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.anton(
                        fontSize: 30,
                        height: 1.05,
                        color: palette.onSurface,
                      ),
                    ),
                  ),
                  if (data.isFriend) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: palette.successContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_rounded,
                            size: 11,
                            color: palette.success,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Ami',
                            style: GoogleFonts.oswald(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: palette.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                profile.memberSinceLabel,
                style: GoogleFonts.oswald(
                  fontSize: 12,
                  color: palette.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  profile.bio.trim().isEmpty
                      ? 'Ce profil n’a pas encore de bio.'
                      : profile.bio,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.oswald(
                    fontSize: 13,
                    height: 1.45,
                    color: profile.bio.trim().isEmpty
                        ? palette.outline
                        : palette.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (data.isFriend)
                SizedBox(
                  width: 190,
                  child: SecondaryActionButton(
                    label: 'Retirer de mes amis',
                    icon: Icons.person_remove_outlined,
                    height: 42,
                    onPressed: () => _removeFriend(context, ref),
                  ),
                )
              else if (data.friendshipStatus == 'outgoing')
                const SecondaryActionButton(
                  label: 'Demande envoyée',
                  icon: Icons.schedule_rounded,
                  height: 42,
                  onPressed: null,
                )
              else if (data.friendshipStatus == 'incoming')
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Refuser la demande',
                      onPressed: () => _declineFriendRequest(context, ref),
                      icon: const Icon(Icons.close_rounded),
                    ),
                    PrimaryActionButton(
                      label: 'Accepter',
                      icon: Icons.check_rounded,
                      height: 42,
                      onPressed: () => _acceptFriendRequest(context, ref),
                    ),
                  ],
                )
              else
                SizedBox(
                  width: 190,
                  child: PrimaryActionButton(
                    label: 'Ajouter en ami',
                    icon: Icons.person_add_alt_1_rounded,
                    height: 42,
                    onPressed: () => _addFriend(context, ref),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(
            color: palette.surfaceLowest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.outlineVariant),
          ),
          child: Row(
            children: [
              _FriendStat(
                value: '${titles.length}',
                label: profile.isPublic ? 'Titres' : 'Privé',
              ),
              _statDivider(palette),
              _FriendStat(value: '${data.sharedLists.length}', label: 'Listes'),
              _statDivider(palette),
              _FriendStat(
                value: '${data.sharedTitlesCount}',
                label: 'Partagés',
              ),
            ],
          ),
        ),
        if (!profile.isPublic)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.surfaceLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 20,
                    color: palette.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Cette collection est privée. '
                      'Seules les listes partagées sont visibles.',
                      style: GoogleFonts.oswald(
                        fontSize: 12.5,
                        height: 1.45,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (profile.isPublic) ...[
          SectionHeader(title: 'Sa collection'),
          if (titles.isEmpty)
            _emptyBlock(
              context,
              palette,
              Icons.movie_outlined,
              'Aucun titre pour le moment.',
            )
          else
            for (final titre in titles.take(6))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _FriendTitleTile(
                  titre: titre,
                  onTap: () => _showTitleSheet(context, ref, titre),
                  onImport: () => _import(context, ref, titre),
                ),
              ),
          if (titles.length > 6)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '+ ${titles.length - 6} autres titres dans sa collection',
                style: GoogleFonts.oswald(fontSize: 11, color: palette.outline),
              ),
            ),
        ],
        SectionHeader(title: 'Listes partagées'),
        if (data.sharedLists.isEmpty)
          _emptyBlock(
            context,
            palette,
            Icons.folder_shared_outlined,
            'Aucune liste partagée par ce profil.',
          )
        else
          for (final list in data.sharedLists)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _FriendListTile(list: list),
            ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            'Les listes d’un ami sont en lecture seule.',
            style: GoogleFonts.oswald(fontSize: 10.5, color: palette.outline),
          ),
        ),
      ],
    );
  }

  Widget _statDivider(AppPalette palette) {
    return Container(width: 1, height: 38, color: palette.outlineVariant);
  }

  Widget _emptyBlock(
    BuildContext context,
    AppPalette palette,
    IconData icon,
    String message,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22, color: palette.outline),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.oswald(
              fontSize: 12.5,
              color: palette.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addFriend(BuildContext context, WidgetRef ref) async {
    final me = ref.read(authProvider);
    if (me?.id == null) return;
    try {
      await ref.read(friendRepositoryProvider).addFriend(me!.id!, friendId);
    } catch (error) {
      if (!context.mounted) return;
      AppSnackBar.show(
        context,
        'Demande non envoyée : $error',
        error: true,
      );
      return;
    }
    ref.invalidate(friendProfileProvider(friendId));
    ref.invalidate(friendRequestsProvider);
    ref.invalidate(friendsProvider);
    ref.invalidate(friendSuggestionsProvider);
    ref.invalidate(friendsCountProvider);
    ref.invalidate(notificationsProvider);
    if (!context.mounted) return;
    AppSnackBar.show(context, 'Demande d’amitié envoyée.');
  }

  Future<void> _acceptFriendRequest(BuildContext context, WidgetRef ref) async {
    final me = ref.read(authProvider);
    if (me?.id == null) return;
    await ref
        .read(friendRepositoryProvider)
        .acceptFriendRequest(me!.id!, friendId);
    ref.invalidate(friendProfileProvider(friendId));
    ref.invalidate(friendRequestsProvider);
    ref.invalidate(friendsProvider);
    ref.invalidate(friendsCountProvider);
    ref.invalidate(notificationsProvider);
    if (!context.mounted) return;
    AppSnackBar.show(context, 'Demande acceptée.');
  }

  Future<void> _declineFriendRequest(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final me = ref.read(authProvider);
    if (me?.id == null) return;
    await ref
        .read(friendRepositoryProvider)
        .declineFriendRequest(me!.id!, friendId);
    ref.invalidate(friendProfileProvider(friendId));
    ref.invalidate(friendRequestsProvider);
    ref.invalidate(friendSuggestionsProvider);
    ref.invalidate(notificationsProvider);
    if (!context.mounted) return;
    AppSnackBar.show(context, 'Demande refusée.');
  }

  Future<void> _removeFriend(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Retirer cet ami ?',
      message: 'Vous ne verrez plus ses listes partagées. Vous pourrez le ré-ajouter plus tard.',
      confirmLabel: 'Retirer',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final me = ref.read(authProvider);
    if (me?.id == null) return;
    await ref.read(friendRepositoryProvider).removeFriend(me!.id!, friendId);
    ref.invalidate(friendProfileProvider(friendId));
    ref.invalidate(friendsProvider);
    ref.invalidate(friendSuggestionsProvider);
    ref.invalidate(friendsCountProvider);
    if (!context.mounted) return;
    AppSnackBar.show(context, 'Amitié retirée.');
  }

  Future<void> _import(BuildContext context, WidgetRef ref, Titre titre) async {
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

  Future<void> _showTitleSheet(
    BuildContext context,
    WidgetRef ref,
    Titre titre,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final palette = AppPalette.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 80,
                        height: 120,
                        child: PosterImage(
                          path: titre.imagePath,
                          title: titre.nom,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            titre.nom,
                            style: GoogleFonts.anton(
                              fontSize: 23,
                              height: 1.08,
                              color: palette.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            titre.subtitle,
                            style: GoogleFonts.oswald(
                              fontSize: 12,
                              color: palette.onSurfaceVariant,
                            ),
                          ),
                          if (titre.vu && titre.note != null) ...[
                            const SizedBox(height: 8),
                            RatingPill(note: titre.note!),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                if (titre.synopsis.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    titre.synopsis,
                    maxLines: 6,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.oswald(
                      fontSize: 13,
                      height: 1.5,
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: PrimaryActionButton(
                    label: 'Importer dans ma collection',
                    icon: Icons.download_rounded,
                    height: 48,
                    onPressed: () async {
                      Navigator.of(sheetContext).pop();
                      await _import(context, ref, titre);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FriendStat extends StatelessWidget {
  const _FriendStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.anton(
                fontSize: 20,
                height: 1,
                color: palette.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.oswald(
                fontSize: 10,
                color: palette.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FriendTitleTile extends StatelessWidget {
  const _FriendTitleTile({
    required this.titre,
    required this.onTap,
    required this.onImport,
  });

  final Titre titre;
  final VoidCallback onTap;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: palette.surfaceLowest,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: palette.outlineVariant),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  width: 40,
                  height: 58,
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
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: palette.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${titre.typeLabel} · ${titre.annee}',
                      style: GoogleFonts.oswald(
                        fontSize: 10.5,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onImport,
                tooltip: 'Importer',
                icon: Icon(
                  Icons.download_rounded,
                  size: 19,
                  color: palette.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FriendListTile extends StatelessWidget {
  const _FriendListTile({required this.list});

  final SharedList list;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: palette.surfaceLowest,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          if (list.id != null) context.push('/liste/${list.id}');
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: palette.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: palette.secondaryContainer,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.playlist_play_rounded,
                  size: 20,
                  color: palette.secondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      list.nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.oswald(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: palette.onSurface,
                      ),
                    ),
                    Text(
                      '${formatCount(list.itemCount, 'titre')}'
                      '${list.description.trim().isEmpty ? '' : ' · ${list.description}'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
        ),
      ),
    );
  }
}
