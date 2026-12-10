import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/formatters.dart';
import '../../data/models/shared_list.dart';
import '../../data/models/user_profile.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/social_providers.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/avatar_view.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/section_header.dart';
import '../../widgets/shared_list_dialogs.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final user = ref.watch(authProvider);
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final dashboard = ref.watch(dashboardProvider).value;
    final friendsAsync = ref.watch(friendsProvider);
    final friendRequestsAsync = ref.watch(friendRequestsProvider);
    final listsAsync = ref.watch(mySharedListsProvider);
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => _refreshSocial(ref, user),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              Row(
                children: [
                  SurfaceIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Retour à la liste',
                    onPressed: () => context.go('/accueil'),
                  ),
                  Expanded(
                    child: Text(
                      'Profil',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.anton(
                        fontSize: 16,
                        color: palette.onSurface,
                      ),
                    ),
                  ),
                  const NotificationBell(),
                  const SizedBox(width: 8),
                  SurfaceIconButton(
                    icon: Icons.settings_outlined,
                    tooltip: 'Réglages',
                    onPressed: () => context.go('/reglages'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: Column(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: palette.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: AvatarView(
                            avatar: user.avatar,
                            fallbackText: user.pseudo,
                            size: 84,
                            radius: 12,
                          ),
                        ),
                        Positioned(
                          right: -5,
                          bottom: -5,
                          child: Material(
                            color: palette.secondary,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () =>
                                  context.push('/avatar?source=settings'),
                              child: const SizedBox(
                                width: 28,
                                height: 28,
                                child: Icon(
                                  Icons.edit_rounded,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user.pseudo,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.anton(
                        fontSize: 20,
                        height: 1.05,
                        color: palette.onSurface,
                      ),
                    ),
                    Text(
                      '@${user.pseudo} · ${user.memberSinceLabel}',
                      style: GoogleFonts.oswald(
                        fontSize: 11,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Text(
                        user.bio.trim().isEmpty
                            ? 'Ajoutez une bio pour présenter vos goûts cinéma.'
                            : user.bio,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.oswald(
                          fontSize: 11.5,
                          height: 1.35,
                          color: user.bio.trim().isEmpty
                              ? palette.outline
                              : palette.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: PrimaryActionButton(
                            label: 'Avatar',
                            icon: Icons.photo_camera_outlined,
                            height: 40,
                            onPressed: () =>
                                context.push('/avatar?source=settings'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SecondaryActionButton(
                            label: 'Partager',
                            icon: Icons.ios_share_rounded,
                            height: 40,
                            onPressed: () => showShareListsSheet(context, ref),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _ProfileStat(
                    value: '${dashboard?.totalCount ?? 0}',
                    label: 'Titres',
                  ),
                  const SizedBox(width: 8),
                  _ProfileStat(
                    value: dashboard?.averageNote == null
                        ? '—'
                        : formatNote(dashboard!.averageNote),
                    label: 'Moyenne',
                    accent: palette.star,
                    suffix: Icons.star_rounded,
                  ),
                  const SizedBox(width: 8),
                  _ProfileStat(
                    value: '${friendsAsync.value?.length ?? 0}',
                    label: 'Amis',
                  ),
                ],
              ),
              SectionHeader(
                title: 'Genres préférés',
                padding: const EdgeInsets.only(top: 14, bottom: 8),
              ),
              if (dashboard == null || dashboard.genres.isEmpty)
                Text(
                  'Vos genres préférés apparaîtront après vos premiers titres.',
                  style: GoogleFonts.oswald(
                    fontSize: 11.5,
                    color: palette.onSurfaceVariant,
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = (constraints.maxWidth - 8) / 2;
                    return Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final genre in dashboard.genres.take(4))
                          SizedBox(
                            width: width,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_box_rounded,
                                  size: 15,
                                  color: palette.primary,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    genre.genre,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.oswald(
                                      fontSize: 11.5,
                                      color: palette.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              SectionHeader(
                title: 'Amis',
                trailing: 'Ajouter',
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                onTrailingTap: () => showAddFriendSheet(context, ref),
              ),
              friendsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, __) => Text(
                  'Impossible de charger vos amis.',
                  style: GoogleFonts.oswald(color: palette.error),
                ),
                data: (friends) {
                  if (friends.isEmpty) {
                    return _InlineEmpty(
                      icon: Icons.people_outline_rounded,
                      text:
                          'Aucun ami pour l’instant. Envoyez une demande pour '
                          'partager vos listes après acceptation.',
                      actionLabel: 'Ajouter un ami',
                      onAction: () => showAddFriendSheet(context, ref),
                    );
                  }
                  return Column(
                    children: [
                      for (final friend in friends)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: _FriendBubble(friend: friend),
                        ),
                    ],
                  );
                },
              ),
              friendRequestsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => Text(
                  'Impossible de charger les demandes d’amitié.',
                  style: GoogleFonts.oswald(color: palette.error),
                ),
                data: (requests) {
                  if (requests.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: 'Demandes reçues',
                        trailing: '${requests.length}',
                        padding: const EdgeInsets.only(top: 12, bottom: 8),
                      ),
                      for (final requester in requests)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: palette.surfaceLow,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                AvatarView(
                                  avatar: requester.avatar,
                                  fallbackText: requester.pseudo,
                                  size: 40,
                                  radius: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    requester.pseudo,
                                    style: GoogleFonts.oswald(
                                      fontSize: 13,
                                      color: palette.onSurface,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Refuser',
                                  onPressed: () async {
                                    await ref
                                        .read(friendRepositoryProvider)
                                        .declineFriendRequest(
                                          user.id!,
                                          requester.id!,
                                        );
                                    ref.invalidate(friendRequestsProvider);
                                    ref.invalidate(friendSuggestionsProvider);
                                    ref.invalidate(notificationsProvider);
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                                IconButton(
                                  tooltip: 'Accepter',
                                  onPressed: () async {
                                    await ref
                                        .read(friendRepositoryProvider)
                                        .acceptFriendRequest(
                                          user.id!,
                                          requester.id!,
                                        );
                                    ref.invalidate(friendRequestsProvider);
                                    ref.invalidate(friendsProvider);
                                    ref.invalidate(friendsCountProvider);
                                    ref.invalidate(friendSuggestionsProvider);
                                    ref.invalidate(notificationsProvider);
                                  },
                                  icon: const Icon(Icons.check_rounded),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              SectionHeader(
                title: 'Listes partagées',
                trailing: 'Créer',
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                onTrailingTap: () => _createList(context, ref),
              ),
              listsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, __) => Text(
                  'Impossible de charger vos listes.',
                  style: GoogleFonts.oswald(color: palette.error),
                ),
                data: (lists) {
                  if (lists.isEmpty) {
                    return _InlineEmpty(
                      icon: Icons.folder_shared_outlined,
                      text:
                          'Créez des sélections de titres à partager avec vos amis. '
                          'Ils pourront les consulter et les importer.',
                      actionLabel: 'Créer une liste',
                      onAction: () => _createList(context, ref),
                    );
                  }
                  return Column(
                    children: [
                      for (final list in lists.take(3))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _SharedListTile(list: list),
                        ),
                      if (lists.length > 3)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: () => context.push('/listes'),
                            child: Text(
                              'Voir mes ${lists.length} listes',
                              style: GoogleFonts.oswald(fontSize: 12.5),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              _PrivacyNote(isPublic: user.isPublic),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _refreshSocial(WidgetRef ref, UserProfile user) async {
    final userId = user.id;
    if (userId == null) return;
    try {
      await ref.read(friendRepositoryProvider).syncRemote(userId);
      await ref
          .read(notificationRepositoryProvider)
          .syncFriendNotifications(userId);
    } catch (_) {
      // Hors ligne : les données déjà en cache restent affichées.
    }
    ref
      ..invalidate(friendsProvider)
      ..invalidate(friendRequestsProvider)
      ..invalidate(friendSuggestionsProvider)
      ..invalidate(friendsCountProvider)
      ..invalidate(notificationsProvider);
  }

  Future<void> _createList(BuildContext context, WidgetRef ref) async {
    final list = await showCreateSharedListDialog(context, ref);
    if (list == null || !context.mounted) return;
    ref.invalidate(mySharedListsProvider);
    AppSnackBar.show(context, 'Liste « ${list.nom} » créée.');
    if (list.id != null) {
      context.push('/liste/${list.id}');
    }
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.value,
    required this.label,
    this.accent,
    this.suffix,
  });

  final String value;
  final String label;
  final Color? accent;
  final IconData? suffix;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: AppPalette.cardSurface(context),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: palette.outlineVariant),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: GoogleFonts.anton(
                    fontSize: 18,
                    height: 1,
                    color: accent ?? palette.onSurface,
                  ),
                ),
                if (suffix != null)
                  Icon(suffix, size: 13, color: accent ?? palette.secondary),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.oswald(
                fontSize: 9.5,
                color: palette.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FriendBubble extends StatelessWidget {
  const _FriendBubble({required this.friend});

  final UserProfile friend;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: palette.surfaceLowest,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => context.push('/ami/${friend.id}'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: palette.outlineVariant),
          ),
          child: Row(
            children: [
              AvatarView(
                avatar: friend.avatar,
                fallbackText: friend.pseudo,
                size: 38,
                radius: 19,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      friend.pseudo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.oswald(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: palette.onSurface,
                      ),
                    ),
                    Text(
                      'Consulter son profil et ses listes',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.oswald(
                        fontSize: 10,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: palette.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SharedListTile extends StatelessWidget {
  const _SharedListTile({required this.list});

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
                      '${formatCount(list.itemCount, 'titre')} · '
                      '${list.isPublic ? 'Partagée' : 'Privée'}',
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

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({
    required this.icon,
    required this.text,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22, color: palette.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.oswald(
              fontSize: 12,
              height: 1.45,
              color: palette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote({required this.isPublic});

  final bool isPublic;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          isPublic ? Icons.public_rounded : Icons.lock_outline_rounded,
          size: 12,
          color: palette.outline,
        ),
        const SizedBox(width: 5),
        Text(
          isPublic ? 'Collection visible par vos amis' : 'Collection privée',
          style: GoogleFonts.oswald(fontSize: 10.5, color: palette.outline),
        ),
      ],
    );
  }
}

Future<void> showAddFriendSheet(BuildContext context, WidgetRef ref) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _AddFriendSheet(),
  );
}

class _AddFriendSheet extends ConsumerStatefulWidget {
  const _AddFriendSheet();

  @override
  ConsumerState<_AddFriendSheet> createState() => _AddFriendSheetState();
}

class _AddFriendSheetState extends ConsumerState<_AddFriendSheet> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  String _searchQuery = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _search(String value) {
    _debounce?.cancel();
    setState(() => _searchQuery = '');
    final query = value.trim();
    if (query.length < 2) return;
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _searchQuery = query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final query = _searchQuery;
    final results = query.length < 2
        ? null
        : ref.watch(friendSearchResultsProvider(query));
    final screenHeight = MediaQuery.sizeOf(context).height;
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: (screenHeight - keyboardHeight) * .78,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ajouter un ami',
                style: GoogleFonts.anton(
                  fontSize: 24,
                  color: palette.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Recherchez le pseudo d’un utilisateur ShowFlix.',
                style: GoogleFonts.oswald(
                  fontSize: 12.5,
                  height: 1.45,
                  color: palette.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: _search,
                decoration: InputDecoration(
                  labelText: 'Pseudo',
                  hintText: 'Saisissez au moins 2 caractères',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Effacer la recherche',
                          onPressed: () {
                            _searchController.clear();
                            _search('');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: query.length < 2
                    ? Center(
                        child: Text(
                          'La recherche fonctionne avec votre compte en ligne.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.oswald(
                            fontSize: 12,
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                      )
                    : results!.when(
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (error, _) => Center(
                          child: Text(
                            'Recherche impossible. Vérifiez votre connexion '
                            'Internet puis réessayez.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.oswald(
                              fontSize: 13,
                              color: palette.error,
                            ),
                          ),
                        ),
                        data: (profiles) {
                          if (profiles.isEmpty) {
                            return Center(
                              child: Text(
                                'Aucun utilisateur disponible ne correspond à '
                                '« $query ». Vérifiez le pseudo ou essayez un '
                                'autre début.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.oswald(
                                  fontSize: 13,
                                  height: 1.45,
                                  color: palette.onSurfaceVariant,
                                ),
                              ),
                            );
                          }
                          return ListView.separated(
                            shrinkWrap: true,
                            itemCount: profiles.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final profile = profiles[index];
                              return Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: palette.surfaceLow,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    AvatarView(
                                      avatar: profile.avatar,
                                      fallbackText: profile.pseudo,
                                      size: 42,
                                      radius: 21,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        profile.pseudo,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.oswald(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: palette.onSurface,
                                        ),
                                      ),
                                    ),
                                    FilledButton(
                                      onPressed: () => _sendRequest(profile),
                                      style: FilledButton.styleFrom(
                                        minimumSize: const Size(0, 40),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                        ),
                                      ),
                                      child: const Text('Demander'),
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
        ),
      ),
    );
  }

  Future<void> _sendRequest(UserProfile profile) async {
    final me = ref.read(authProvider);
    final friendId = profile.id;
    if (me?.id == null || friendId == null) return;
    try {
      await ref.read(friendRepositoryProvider).addFriend(me!.id!, friendId);
      ref
        ..invalidate(friendRequestsProvider)
        ..invalidate(friendsProvider)
        ..invalidate(friendSuggestionsProvider)
        ..invalidate(friendProfileProvider)
        ..invalidate(friendSearchResultsProvider(_searchQuery))
        ..invalidate(friendsCountProvider);
      if (mounted) {
        AppSnackBar.show(
          context,
          'Demande enregistrée pour ${profile.pseudo}.',
        );
      }
    } catch (error) {
      if (mounted) {
        AppSnackBar.show(context, 'Impossible d’envoyer la demande : $error');
      }
    }
  }
}
