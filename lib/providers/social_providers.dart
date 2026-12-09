import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/shared_list.dart';
import '../data/models/titre.dart';
import '../data/models/user_profile.dart';
import 'app_providers.dart';
import 'auth_provider.dart';

final mySharedListsProvider = FutureProvider<List<SharedList>>((ref) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return const [];
  return ref.read(sharedListRepositoryProvider).getOwnLists(user!.id!);
});

final sharedWithMeProvider = FutureProvider<List<SharedList>>((ref) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return const [];
  return ref.read(sharedListRepositoryProvider).getSharedWithMe(user!.id!);
});

final sharedListDetailProvider = FutureProvider.family<SharedListDetail?, int>((
  ref,
  listId,
) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return null;
  return ref
      .read(sharedListRepositoryProvider)
      .getDetail(listId: listId, viewerId: user!.id!);
});

final publicListsByOwnerProvider = FutureProvider.family<List<SharedList>, int>(
  (ref, ownerId) {
    return ref
        .read(sharedListRepositoryProvider)
        .getPublicListsByOwner(ownerId);
  },
);

final friendsProvider = FutureProvider<List<UserProfile>>((ref) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return const [];
  return ref.read(friendRepositoryProvider).getFriends(user!.id!);
});

final friendRequestsProvider = FutureProvider<List<UserProfile>>((ref) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return const [];
  return ref.read(friendRepositoryProvider).getFriendRequests(user!.id!);
});

final friendSuggestionsProvider = FutureProvider<List<UserProfile>>((ref) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return const [];
  return ref.read(friendRepositoryProvider).getSuggestions(user!.id!);
});

final friendSearchResultsProvider =
    FutureProvider.family<List<UserProfile>, String>((ref, query) {
      final user = ref.watch(authProvider);
      if (user?.id == null || query.trim().length < 2) {
        return const [];
      }
      return ref
          .read(friendRepositoryProvider)
          .searchByPseudo(user!.id!, query);
    });

final friendsCountProvider = FutureProvider<int>((ref) {
  final user = ref.watch(authProvider);
  if (user?.id == null) return 0;
  return ref.read(friendRepositoryProvider).friendCount(user!.id!);
});

final friendSharedTitlesCountProvider = FutureProvider.family<int, int>((
  ref,
  friendId,
) {
  return ref.read(friendRepositoryProvider).sharedTitlesCount(friendId);
});

@immutable
class FriendProfileData {
  const FriendProfileData({
    required this.profile,
    required this.titles,
    required this.sharedLists,
    required this.isFriend,
    required this.friendshipStatus,
    required this.sharedTitlesCount,
  });

  final UserProfile profile;
  final List<Titre> titles;
  final List<SharedList> sharedLists;
  final bool isFriend;
  final String? friendshipStatus;
  final int sharedTitlesCount;
}

final friendProfileProvider = FutureProvider.family<FriendProfileData?, int>((
  ref,
  friendId,
) async {
  final current = ref.watch(authProvider);
  if (current?.id == null) return null;

  final friendRepo = ref.read(friendRepositoryProvider);
  final profile = await friendRepo.getProfile(friendId);
  if (profile == null) return null;

  final isFriend = await friendRepo.areFriends(current!.id!, friendId);
  final friendshipStatus = await friendRepo.relationshipStatus(
    current.id!,
    friendId,
  );
  final titles = profile.isPublic
      ? await ref.read(titreRepositoryProvider).getAll(friendId)
      : const <Titre>[];
  final lists = await ref
      .read(sharedListRepositoryProvider)
      .getPublicListsByOwner(friendId);
  final sharedTitles = await friendRepo.sharedTitlesCount(friendId);

  return FriendProfileData(
    profile: profile,
    titles: titles,
    sharedLists: lists,
    isFriend: isFriend,
    friendshipStatus: friendshipStatus,
    sharedTitlesCount: sharedTitles,
  );
});
