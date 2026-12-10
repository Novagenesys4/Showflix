import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/app_notification.dart';
import 'app_providers.dart';
import 'auth_provider.dart';
import 'social_providers.dart';

/// Notifications du profil connecté, synchronisées avec les demandes d'ami.
final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<AppNotification>>(
      NotificationsNotifier.new,
    );

class NotificationsNotifier extends AsyncNotifier<List<AppNotification>> {
  @override
  Future<List<AppNotification>> build() async {
    final userId = ref.watch(authProvider.select((user) => user?.id));
    if (userId == null) return const [];
    // La synchronisation distante est déclenchée par la couche application
    // (retour au premier plan, reconnexion, minuteur) et par [refresh] ; ici on
    // lit uniquement le cache local pour ne pas multiplier les requêtes.
    return ref.read(notificationRepositoryProvider).getAll(userId);
  }

  /// Rafraîchit les amitiés distantes puis reconstruit la liste locale.
  Future<void> refresh() async {
    final userId = ref.read(authProvider)?.id;
    if (userId == null) {
      state = const AsyncData([]);
      return;
    }
    state = await AsyncValue.guard(() async {
      await _sync(userId);
      return ref.read(notificationRepositoryProvider).getAll(userId);
    });
    ref
      ..invalidate(friendRequestsProvider)
      ..invalidate(friendsProvider)
      ..invalidate(friendSuggestionsProvider);
  }

  Future<void> markAllRead() async {
    final userId = ref.read(authProvider)?.id;
    if (userId == null) return;
    await ref.read(notificationRepositoryProvider).markAllRead(userId);
    final current = state.value ?? const <AppNotification>[];
    state = AsyncData([
      for (final notification in current) notification.copyWith(isRead: true),
    ]);
  }

  Future<void> markRead(AppNotification notification) async {
    final id = notification.id;
    if (id == null) return;
    await ref.read(notificationRepositoryProvider).markRead(id);
    final current = state.value ?? const <AppNotification>[];
    state = AsyncData([
      for (final item in current)
        if (item.id == id) item.copyWith(isRead: true) else item,
    ]);
  }

  Future<void> _sync(int userId) async {
    try {
      await ref.read(friendRepositoryProvider).syncRemote(userId);
    } catch (_) {
      // Hors ligne : on continue avec les données déjà en cache.
    }
    try {
      await ref
          .read(notificationRepositoryProvider)
          .syncFriendNotifications(userId);
    } catch (_) {
      // Une notification manquante ne doit jamais bloquer l'application.
    }
  }
}

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notifications =
      ref.watch(notificationsProvider).value ?? const <AppNotification>[];
  return notifications.where((notification) => !notification.isRead).length;
});
