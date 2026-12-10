import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import 'app_providers.dart';
import 'auth_provider.dart';
import 'notifications_provider.dart';
import 'social_providers.dart';

/// Écoute les changements d'amitié de l'utilisateur connecté.
///
/// Grâce à Supabase Realtime, une demande d'ami reçue sur un autre appareil
/// apparaît immédiatement dans l'application (et déclenche sa notification),
/// sans attendre la prochaine synchronisation périodique.
final friendshipRealtimeProvider = Provider<bool>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final remoteId = ref.watch(
    authProvider.select((user) => user?.supabaseUserId),
  );
  if (client == null || remoteId == null) return false;
  // Sans session correspondant au profil local, Realtime ne recevrait rien :
  // la synchronisation périodique reprendra après une connexion en ligne.
  if (client.auth.currentUser?.id != remoteId) return false;

  final channel = client.channel(
    'friendships:$remoteId:${DateTime.now().microsecondsSinceEpoch}',
  );

  void onChange(supabase.PostgresChangePayload _) {
    unawaited(_refresh(ref));
  }

  channel
    ..onPostgresChanges(
      event: supabase.PostgresChangeEvent.all,
      schema: 'public',
      table: 'friendships',
      filter: supabase.PostgresChangeFilter(
        type: supabase.PostgresChangeFilterType.eq,
        column: 'recipient_id',
        value: remoteId,
      ),
      callback: onChange,
    )
    ..onPostgresChanges(
      event: supabase.PostgresChangeEvent.all,
      schema: 'public',
      table: 'friendships',
      filter: supabase.PostgresChangeFilter(
        type: supabase.PostgresChangeFilterType.eq,
        column: 'requester_id',
        value: remoteId,
      ),
      callback: onChange,
    )
    ..subscribe();

  ref.onDispose(() {
    unawaited(client.removeChannel(channel));
  });

  return true;
});

Future<void> _refresh(Ref ref) async {
  final userId = ref.read(authProvider)?.id;
  if (userId == null) return;
  try {
    await ref.read(friendRepositoryProvider).syncRemote(userId);
    await ref
        .read(notificationRepositoryProvider)
        .syncFriendNotifications(userId);
  } catch (_) {
    // Le poll périodique prendra le relais si le temps réel échoue.
  }
  ref
    ..invalidate(friendRequestsProvider)
    ..invalidate(friendsProvider)
    ..invalidate(friendSuggestionsProvider)
    ..invalidate(notificationsProvider);
}
