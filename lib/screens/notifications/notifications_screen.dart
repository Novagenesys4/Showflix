import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_palette.dart';
import '../../core/formatters.dart';
import '../../data/models/app_notification.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/social_providers.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/empty_state.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final Set<String> _busy = {};

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final notificationsAsync = ref.watch(notificationsProvider);
    final pendingRequests = ref.watch(friendRequestsProvider).value ?? const [];
    final pendingIds = {
      for (final profile in pendingRequests)
        if (profile.id != null) profile.id!,
    };

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/accueil'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          'Notifications',
          style: GoogleFonts.anton(fontSize: 19, color: palette.onSurface),
        ),
        actions: [
          TextButton(
            onPressed: () => _markAllRead(),
            child: Text(
              'Tout lire',
              style: GoogleFonts.oswald(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(notificationsProvider.notifier).refresh(),
        child: notificationsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              const SizedBox(height: 100),
              EmptyState(
                icon: Icons.cloud_off_rounded,
                title: 'Notifications indisponibles',
                message:
                    'Impossible de charger vos notifications pour le moment.',
                actionLabel: 'Réessayer',
                actionIcon: Icons.refresh_rounded,
                onAction: () =>
                    ref.read(notificationsProvider.notifier).refresh(),
              ),
            ],
          ),
          data: (notifications) {
            if (notifications.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: const [
                  SizedBox(height: 80),
                  EmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: 'Aucune notification',
                    message:
                        'Les demandes d’ami et les acceptations apparaîtront '
                        'ici dès qu’elles arriveront.',
                  ),
                ],
              );
            }
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              itemCount: notifications.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      notifications.any((item) => !item.isRead)
                          ? 'Vous avez des nouveautés.'
                          : 'Tout est à jour.',
                      style: GoogleFonts.oswald(
                        fontSize: 12,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                final notification = notifications[index - 1];
                final isPendingRequest =
                    notification.isFriendRequest &&
                    notification.profileId != null &&
                    pendingIds.contains(notification.profileId);
                return _NotificationTile(
                  notification: notification,
                  canRespond: isPendingRequest,
                  busy: _busy.contains(notification.dedupeKey),
                  onTap: () => _openNotification(notification),
                  onAccept: () => _accept(notification),
                  onDecline: () => _decline(notification),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _markAllRead() async {
    await ref.read(notificationsProvider.notifier).markAllRead();
    if (!mounted) return;
    AppSnackBar.show(context, 'Toutes les notifications sont lues.');
  }

  Future<void> _openNotification(AppNotification notification) async {
    await ref.read(notificationsProvider.notifier).markRead(notification);
    if (!mounted) return;
    final profileId = notification.profileId;
    if (profileId != null) context.push('/ami/$profileId');
  }

  Future<void> _accept(AppNotification notification) async {
    final me = ref.read(authProvider);
    final profileId = notification.profileId;
    if (me?.id == null || profileId == null) return;
    _setBusy(notification.dedupeKey, true);
    try {
      await ref
          .read(friendRepositoryProvider)
          .acceptFriendRequest(me!.id!, profileId);
      await ref.read(notificationsProvider.notifier).refresh();
      if (!mounted) return;
      AppSnackBar.show(context, 'Demande acceptée.');
    } catch (error) {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        'Impossible d’accepter la demande : $error',
        error: true,
      );
    } finally {
      _setBusy(notification.dedupeKey, false);
    }
  }

  Future<void> _decline(AppNotification notification) async {
    final me = ref.read(authProvider);
    final profileId = notification.profileId;
    if (me?.id == null || profileId == null) return;
    _setBusy(notification.dedupeKey, true);
    try {
      await ref
          .read(friendRepositoryProvider)
          .declineFriendRequest(me!.id!, profileId);
      await ref.read(notificationsProvider.notifier).refresh();
      if (!mounted) return;
      AppSnackBar.show(context, 'Demande refusée.');
    } catch (error) {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        'Impossible de refuser la demande : $error',
        error: true,
      );
    } finally {
      _setBusy(notification.dedupeKey, false);
    }
  }

  void _setBusy(String key, bool value) {
    if (!mounted) return;
    setState(() {
      if (value) {
        _busy.add(key);
      } else {
        _busy.remove(key);
      }
    });
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.canRespond,
    required this.busy,
    required this.onTap,
    required this.onAccept,
    required this.onDecline,
  });

  final AppNotification notification;
  final bool canRespond;
  final bool busy;
  final VoidCallback onTap;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final accent = switch (notification.type) {
      AppNotificationType.friendRequest => palette.secondary,
      AppNotificationType.friendAccepted => palette.success,
      AppNotificationType.sharedList => palette.primary,
      AppNotificationType.info => palette.onSurfaceVariant,
    };
    final icon = switch (notification.type) {
      AppNotificationType.friendRequest => Icons.person_add_alt_1_rounded,
      AppNotificationType.friendAccepted => Icons.how_to_reg_rounded,
      AppNotificationType.sharedList => Icons.folder_shared_rounded,
      AppNotificationType.info => Icons.info_outline_rounded,
    };

    return Material(
      color: notification.isRead
          ? palette.surfaceLowest
          : AppPalette.cardSurface(context),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: notification.isRead
                  ? palette.outlineVariant
                  : accent.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LeadingIcon(icon: icon, accent: accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                notification.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.oswald(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: palette.onSurface,
                                ),
                              ),
                            ),
                            if (!notification.isRead)
                              Container(
                                width: 7,
                                height: 7,
                                margin: const EdgeInsets.only(left: 6),
                                decoration: BoxDecoration(
                                  color: accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          notification.body,
                          style: GoogleFonts.oswald(
                            fontSize: 12,
                            height: 1.4,
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatRelative(notification.createdAt),
                          style: GoogleFonts.oswald(
                            fontSize: 10,
                            color: palette.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (canRespond) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: busy ? null : onDecline,
                      child: const Text('Refuser'),
                    ),
                    const SizedBox(width: 6),
                    FilledButton(
                      onPressed: busy ? null : onAccept,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      child: busy
                          ? const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Accepter'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LeadingIcon extends StatelessWidget {
  const _LeadingIcon({required this.icon, required this.accent});

  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 20, color: accent),
    );
  }
}

String _formatRelative(DateTime date) {
  final now = DateTime.now();
  final difference = now.difference(date);
  if (difference.inMinutes < 1) return 'À l’instant';
  if (difference.inMinutes < 60) {
    final minutes = difference.inMinutes;
    return 'Il y a $minutes min';
  }
  if (difference.inHours < 24) {
    final hours = difference.inHours;
    return 'Il y a $hours h';
  }
  if (difference.inDays < 7) {
    final days = difference.inDays;
    return 'Il y a $days j';
  }
  return formatShortDate(date);
}
