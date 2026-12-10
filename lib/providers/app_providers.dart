import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/database/app_database.dart';
import '../data/models/user_profile.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/friend_repository.dart';
import '../data/repositories/notification_repository.dart';
import '../data/repositories/shared_list_repository.dart';
import '../data/repositories/titre_repository.dart';
import '../services/image_storage_service.dart';
import '../services/supabase_sync_service.dart';
import '../services/tmdb_service.dart';

/// Remplacé dans `main()` par l'instance réellement chargée.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden');
});

final databaseProvider = Provider<AppDatabase>((ref) => AppDatabase.instance);

final supabaseClientProvider = Provider<SupabaseClient?>((ref) => null);

final supabaseSyncServiceProvider = Provider<SupabaseSyncService>((ref) {
  return SupabaseSyncService(
    ref.watch(databaseProvider),
    ref.watch(supabaseClientProvider),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(databaseProvider),
    ref.watch(supabaseClientProvider),
  );
});

final titreRepositoryProvider = Provider<TitreRepository>((ref) {
  return TitreRepository(
    ref.watch(databaseProvider),
    ref.watch(supabaseSyncServiceProvider),
  );
});

final sharedListRepositoryProvider = Provider<SharedListRepository>((ref) {
  return SharedListRepository(
    ref.watch(databaseProvider),
    ref.watch(titreRepositoryProvider),
    ref.watch(supabaseSyncServiceProvider),
  );
});

final friendRepositoryProvider = Provider<FriendRepository>((ref) {
  return FriendRepository(
    ref.watch(databaseProvider),
    ref.watch(supabaseClientProvider),
  );
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(ref.watch(databaseProvider));
});

final imageStorageProvider = Provider<ImageStorageService>((ref) {
  return ImageStorageService();
});

final tmdbServiceProvider = Provider<TmdbService>((ref) {
  return TmdbService(ref.watch(sharedPreferencesProvider));
});

/// Tous les profils locaux affichés sur l'écran de connexion.
final profilesProvider = FutureProvider<List<UserProfile>>((ref) {
  return ref.watch(authRepositoryProvider).getProfiles();
});
