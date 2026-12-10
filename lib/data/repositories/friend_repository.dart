import 'package:http/http.dart' show ClientException;
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../database/app_database.dart';
import '../models/user_profile.dart';

/// Erreur métier expliquant pourquoi une action sociale n'a pas pu aboutir.
class FriendException implements Exception {
  const FriendException(this.message);

  final String message;

  @override
  String toString() => message;
}

class FriendRepository {
  FriendRepository(this._database, [this._supabase]);

  final AppDatabase _database;
  final supabase.SupabaseClient? _supabase;

  /// Empêche deux synchronisations simultanées pour le même utilisateur.
  final Map<int, Future<void>> _syncInProgress = {};

  Future<List<UserProfile>> getFriends(int userId) async {
    await _syncRemote(userId);
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''SELECT p.* FROM profiles p
         INNER JOIN friendships f ON f.friend_id = p.id
         WHERE f.user_id = ? AND f.status = 'accepted'
         ORDER BY p.pseudo COLLATE NOCASE ASC''',
      [userId],
    );
    return rows.map(UserProfile.fromMap).toList();
  }

  Future<List<UserProfile>> getFriendRequests(int userId) async {
    await _syncRemote(userId);
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''SELECT p.* FROM profiles p
         INNER JOIN friendships f ON f.user_id = p.id
         WHERE f.friend_id = ? AND f.status = 'pending'
         ORDER BY f.created_at DESC''',
      [userId],
    );
    return rows.map(UserProfile.fromMap).toList();
  }

  Future<List<UserProfile>> getSuggestions(int userId) async {
    await _syncRemote(userId);
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''SELECT * FROM profiles
         WHERE id != ?
           AND id NOT IN (
             SELECT CASE WHEN user_id = ? THEN friend_id ELSE user_id END
             FROM friendships
             WHERE (user_id = ? OR friend_id = ?)
               AND status IN ('pending', 'accepted')
           )
         ORDER BY pseudo COLLATE NOCASE ASC''',
      [userId, userId, userId, userId],
    );
    return rows.map(UserProfile.fromMap).toList();
  }

  Future<List<UserProfile>> searchByPseudo(int userId, String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.length < 2) return const [];
    final client = _supabase;
    if (client == null) {
      throw StateError('La recherche d’amis nécessite une connexion Internet.');
    }
    final current = await getProfile(userId);
    final currentRemoteId = current?.supabaseUserId;
    if (currentRemoteId == null ||
        client.auth.currentUser?.id != currentRemoteId) {
      throw StateError(
        'Connectez-vous à votre compte en ligne pour rechercher des amis.',
      );
    }

    final result = await client.rpc(
      'search_profiles_by_pseudo',
      params: {'p_query': cleanQuery},
    );
    final profiles = <UserProfile>[];
    for (final value in result as List) {
      final row = Map<String, dynamic>.from(value as Map);
      final profile = await _cacheRemoteProfile(row);
      if (profile.id == null || profile.id == userId) continue;
      if (await relationshipStatus(userId, profile.id!) != null) continue;
      profiles.add(profile);
    }
    return profiles;
  }

  Future<UserProfile?> getProfile(int id) async {
    final db = await _database.database;
    final rows = await db.query(
      'profiles',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  Future<bool> areFriends(int userId, int friendId) async {
    final db = await _database.database;
    final rows = await db.query(
      'friendships',
      columns: ['user_id'],
      where: 'user_id = ? AND friend_id = ? AND status = ?',
      whereArgs: [userId, friendId, 'accepted'],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<String?> relationshipStatus(int userId, int friendId) async {
    final db = await _database.database;
    final rows = await db.query(
      'friendships',
      where:
          '((user_id = ? AND friend_id = ?) OR '
          '(user_id = ? AND friend_id = ?)) AND status != ?',
      whereArgs: [userId, friendId, friendId, userId, 'removed'],
    );
    if (rows.any((row) => row['status'] == 'accepted')) return 'accepted';
    for (final row in rows) {
      if (row['status'] != 'pending') continue;
      return row['user_id'] == userId ? 'outgoing' : 'incoming';
    }
    return null;
  }

  Future<void> addFriend(int userId, int friendId) async {
    if (userId == friendId) return;
    final client = _supabase;
    final me = await getProfile(userId);
    final remoteId = me?.supabaseUserId;
    // La gestion d'amis est globale : sans compte en ligne, une demande
    // resterait purement locale et n'atteindrait jamais l'autre utilisateur.
    if (client == null || remoteId == null) {
      throw const FriendException(
        'Connectez-vous à votre compte en ligne pour envoyer une demande '
        'd’ami.',
      );
    }
    if (client.auth.currentUser?.id != remoteId) {
      throw const FriendException(
        'Connectez-vous à votre compte en ligne pour envoyer une demande '
        'd’ami.',
      );
    }
    final friend = await getProfile(friendId);
    if (friend?.supabaseUserId == null) {
      throw const FriendException(
        'Ce profil n’est pas lié à un compte en ligne : impossible de lui '
        'envoyer une demande.',
      );
    }
    final db = await _database.database;
    final now = DateTime.now().toIso8601String();
    final existing = await db.query(
      'friendships',
      where: 'user_id = ? AND friend_id = ?',
      whereArgs: [userId, friendId],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      final status = existing.first['status'] as String?;
      if (status == 'pending' || status == 'accepted') return;
      await db.update(
        'friendships',
        {
          'status': 'pending',
          'remote_id': null,
          'created_at': now,
          'updated_at': now,
          'requested_by_me': 1,
        },
        where: 'user_id = ? AND friend_id = ?',
        whereArgs: [userId, friendId],
      );
      await _syncNow(userId);
      return;
    }
    await db.insert('friendships', {
      'user_id': userId,
      'friend_id': friendId,
      'status': 'pending',
      'created_at': now,
      'updated_at': now,
      'requested_by_me': 1,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    await _syncNow(userId);
  }

  Future<void> acceptFriendRequest(int userId, int requesterId) async {
    final db = await _database.database;
    final now = DateTime.now().toIso8601String();
    await db.transaction((txn) async {
      final request = await txn.query(
        'friendships',
        where: 'user_id = ? AND friend_id = ? AND status = ?',
        whereArgs: [requesterId, userId, 'pending'],
        limit: 1,
      );
      if (request.isEmpty) return;
      final row = request.first;
      await txn.update(
        'friendships',
        {'status': 'accepted', 'updated_at': now},
        where: 'user_id = ? AND friend_id = ?',
        whereArgs: [requesterId, userId],
      );
      await txn.insert('friendships', {
        'user_id': userId,
        'friend_id': requesterId,
        'remote_id': row['remote_id'],
        'status': 'accepted',
        'created_at': row['created_at'],
        'updated_at': now,
        'requested_by_me': row['requested_by_me'] ?? 0,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
    await _syncRemote(userId);
  }

  Future<void> declineFriendRequest(int userId, int requesterId) async {
    final db = await _database.database;
    await db.update(
      'friendships',
      {'status': 'removed', 'updated_at': DateTime.now().toIso8601String()},
      where: 'user_id = ? AND friend_id = ? AND status = ?',
      whereArgs: [requesterId, userId, 'pending'],
    );
    await _syncRemote(userId);
  }

  Future<void> removeFriend(int userId, int friendId) async {
    final db = await _database.database;
    await db.update(
      'friendships',
      {'status': 'removed', 'updated_at': DateTime.now().toIso8601String()},
      where:
          '(user_id = ? AND friend_id = ?) OR (user_id = ? AND friend_id = ?)',
      whereArgs: [userId, friendId, friendId, userId],
    );
    await _syncRemote(userId);
  }

  Future<int> friendCount(int userId) async {
    final db = await _database.database;
    final result = await db.rawQuery(
      '''SELECT COUNT(*) AS total FROM friendships
         WHERE user_id = ? AND status = 'accepted' ''',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> sharedTitlesCount(int userId) async {
    final db = await _database.database;
    final result = await db.rawQuery(
      '''SELECT COUNT(*) AS total
         FROM shared_list_items i
         INNER JOIN shared_lists l ON l.id = i.list_id
         WHERE l.owner_id = ? AND l.is_public = 1''',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> listCount(int userId) async {
    final db = await _database.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM shared_lists WHERE owner_id = ?',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Synchronise les amitiés avec Supabase.
  ///
  /// La méthode est publique afin que le système de notifications puisse
  /// rafraîchir les demandes sans passer par la liste d'amis.
  Future<void> syncRemote(int userId) async {
    final existing = _syncInProgress[userId];
    if (existing != null) return existing;
    final sync = _performSync(userId);
    _syncInProgress[userId] = sync;
    try {
      await sync;
    } finally {
      _syncInProgress.remove(userId);
    }
  }

  Future<void> _syncRemote(int userId) => syncRemote(userId);

  /// Force une synchronisation après une modification locale.
  ///
  /// Si une synchronisation est déjà en cours, elle a pu démarrer avant
  /// l'écriture locale : on attend sa fin avant de relancer, sinon la nouvelle
  /// demande d'ami ne serait jamais envoyée à Supabase.
  Future<void> _syncNow(int userId) async {
    final existing = _syncInProgress[userId];
    if (existing != null) {
      try {
        await existing;
      } catch (_) {
        // La synchronisation suivante retentera l'envoi.
      }
    }
    await syncRemote(userId);
  }

  Future<void> _performSync(int userId) async {
    final client = _supabase;
    if (client == null) return;
    final current = await getProfile(userId);
    final remoteId = current?.supabaseUserId;
    if (remoteId == null) return;

    // Ne jamais interroger Supabase avec la session d'un autre profil local :
    // cela masquerait les demandes reçues, voire les marquerait comme retirées.
    if (client.auth.currentUser?.id != remoteId) return;

    try {
      await _pushLocalChanges(client, userId, remoteId);
      final relations = await _fetchRemoteRelations(client, remoteId);
      await _applyRemoteRelations(userId, remoteId, relations);
    } on supabase.AuthRetryableFetchException {
      return;
    } on ClientException {
      return;
    } on supabase.PostgrestException {
      return;
    }
  }

  Future<void> _pushLocalChanges(
    supabase.SupabaseClient client,
    int userId,
    String remoteId,
  ) async {
    final db = await _database.database;
    final now = DateTime.now().toIso8601String();

    // Anciennes amitiés locales sans contrepartie distante : elles doivent
    // redevenir des demandes en attente pour être envoyées à Supabase.
    final legacyAccepted = await db.query(
      'friendships',
      where: 'user_id = ? AND status = ? AND remote_id IS NULL',
      whereArgs: [userId, 'accepted'],
    );
    for (final relation in legacyAccepted) {
      final friendId = relation['friend_id'] as int;
      final friend = await getProfile(friendId);
      if (friend?.supabaseUserId == null) continue;
      await db.update(
        'friendships',
        {'status': 'pending', 'updated_at': now, 'requested_by_me': 1},
        where:
            '(user_id = ? AND friend_id = ?) OR '
            '(user_id = ? AND friend_id = ?)',
        whereArgs: [userId, friendId, friendId, userId],
      );
    }

    // Demandes envoyées depuis cet appareil et pas encore présentes en ligne.
    final pending = await db.query(
      'friendships',
      where: 'user_id = ? AND status = ?',
      whereArgs: [userId, 'pending'],
    );
    for (final relation in pending) {
      if (relation['remote_id'] != null) continue;
      final friendId = relation['friend_id'] as int;
      final friend = await getProfile(friendId);
      final friendRemoteId = friend?.supabaseUserId;
      if (friendRemoteId == null) continue;

      String? relationId;
      final existing = await client
          .from('friendships')
          .select('id')
          .eq('requester_id', remoteId)
          .eq('recipient_id', friendRemoteId)
          .maybeSingle();
      if (existing != null) {
        relationId = existing['id'] as String;
      } else {
        try {
          final created = await client
              .from('friendships')
              .insert({
                'requester_id': remoteId,
                'recipient_id': friendRemoteId,
                'status': 'pending',
              })
              .select('id')
              .single();
          relationId = created['id'] as String;
        } on supabase.PostgrestException catch (error) {
          if (error.code != '23505') rethrow;
          final duplicate = await client
              .from('friendships')
              .select('id')
              .eq('requester_id', remoteId)
              .eq('recipient_id', friendRemoteId)
              .maybeSingle();
          relationId = duplicate?['id'] as String?;
        }
      }
      if (relationId == null) continue;
      await db.update(
        'friendships',
        {'remote_id': relationId, 'updated_at': now},
        where: 'user_id = ? AND friend_id = ?',
        whereArgs: [userId, friendId],
      );
    }

    // Demandes reçues et acceptées sur cet appareil : on propage l'acceptation.
    final acceptedRequests = await db.query(
      'friendships',
      where:
          'user_id != ? AND friend_id = ? '
          'AND status = ? AND remote_id IS NOT NULL',
      whereArgs: [userId, userId, 'accepted'],
    );
    for (final relation in acceptedRequests) {
      await client
          .from('friendships')
          .update({'status': 'accepted'})
          .eq('id', relation['remote_id'] as String)
          .eq('recipient_id', remoteId)
          .eq('status', 'pending');
    }

    // Relations retirées ou demandes refusées : suppression distante.
    final removed = await db.query(
      'friendships',
      where:
          'status = ? AND remote_id IS NOT NULL '
          'AND (user_id = ? OR friend_id = ?)',
      whereArgs: ['removed', userId, userId],
    );
    final removedIds = removed.map((row) => row['remote_id'] as String).toSet();
    for (final id in removedIds) {
      await client.from('friendships').delete().eq('id', id);
    }
    if (removedIds.isNotEmpty) {
      await db.update(
        'friendships',
        {'remote_id': null},
        where:
            'remote_id IN (${List.filled(removedIds.length, '?').join(', ')})',
        whereArgs: removedIds.toList(),
      );
    }
  }

  Future<List<_RemoteRelation>> _fetchRemoteRelations(
    supabase.SupabaseClient client,
    String remoteId,
  ) async {
    try {
      final result = await client.rpc('list_my_friendships');
      final relations = <_RemoteRelation>[];
      for (final value in result as List) {
        final row = Map<String, dynamic>.from(value as Map);
        final otherId = row['other_id'] as String?;
        if (otherId == null) continue;
        relations.add(
          _RemoteRelation(
            id: row['id'] as String,
            requesterId: row['requester_id'] as String,
            recipientId: row['recipient_id'] as String,
            status: row['status'] as String? ?? 'pending',
            createdAt:
                row['created_at'] as String? ??
                DateTime.now().toUtc().toIso8601String(),
            updatedAt:
                row['updated_at'] as String? ??
                row['created_at'] as String? ??
                '',
            otherProfile: {
              'id': otherId,
              'pseudo': row['other_pseudo'],
              'avatar': row['other_avatar'],
              'bio': row['other_bio'],
              'is_public': row['other_is_public'],
              'created_at': row['other_created_at'],
            },
          ),
        );
      }
      return relations;
    } on supabase.PostgrestException {
      // Compatibilité avec une base distante qui n'a pas encore reçu la
      // migration ajoutant la fonction `list_my_friendships`.
      return _fetchRemoteRelationsLegacy(client, remoteId);
    }
  }

  Future<List<_RemoteRelation>> _fetchRemoteRelationsLegacy(
    supabase.SupabaseClient client,
    String remoteId,
  ) async {
    final outgoing = await client
        .from('friendships')
        .select()
        .eq('requester_id', remoteId);
    final incoming = await client
        .from('friendships')
        .select()
        .eq('recipient_id', remoteId);
    final relations = <_RemoteRelation>[];
    for (final row in [...outgoing, ...incoming]) {
      final requester = row['requester_id'] as String;
      final recipient = row['recipient_id'] as String;
      final otherRemoteId = requester == remoteId ? recipient : requester;
      final profile = await _fetchRemoteProfile(client, otherRemoteId);
      relations.add(
        _RemoteRelation(
          id: row['id'] as String,
          requesterId: requester,
          recipientId: recipient,
          status: row['status'] as String? ?? 'pending',
          createdAt: row['created_at'] as String? ?? '',
          updatedAt: row['updated_at'] as String? ?? '',
          otherProfile: profile,
        ),
      );
    }
    return relations;
  }

  Future<Map<String, dynamic>?> _fetchRemoteProfile(
    supabase.SupabaseClient client,
    String remoteId,
  ) async {
    try {
      return await client
          .from('profiles')
          .select()
          .eq('id', remoteId)
          .maybeSingle();
    } on supabase.PostgrestException {
      return null;
    }
  }

  Future<void> _applyRemoteRelations(
    int userId,
    String remoteId,
    List<_RemoteRelation> relations,
  ) async {
    final db = await _database.database;
    final remoteById = {
      for (final relation in relations) relation.id: relation,
    };

    final localCloudRows = await db.query(
      'friendships',
      where:
          'remote_id IS NOT NULL AND (user_id = ? OR friend_id = ?) '
          'AND status IN (?, ?)',
      whereArgs: [userId, userId, 'pending', 'accepted'],
    );
    for (final relation in localCloudRows) {
      final relationId = relation['remote_id'] as String?;
      if (relationId == null || remoteById.containsKey(relationId)) continue;
      await db.update(
        'friendships',
        {'status': 'removed'},
        where: 'remote_id = ?',
        whereArgs: [relationId],
      );
    }

    for (final relation in relations) {
      final otherRemoteId = relation.requesterId == remoteId
          ? relation.recipientId
          : relation.requesterId;
      final friend = await _cacheRemoteProfileRow(
        relation.otherProfile,
        fallbackId: otherRemoteId,
      );
      if (friend?.id == null) continue;
      final fromId = relation.requesterId == remoteId ? userId : friend!.id!;
      final toId = relation.requesterId == remoteId ? friend!.id! : userId;
      final requestedByMe = relation.requesterId == remoteId;
      if (relation.status == 'accepted') {
        await _insertLocalRelation(
          db,
          fromId,
          toId,
          relation.id,
          'accepted',
          relation.createdAt,
          relation.updatedAt,
          requestedByMe,
        );
        await _insertLocalRelation(
          db,
          toId,
          fromId,
          relation.id,
          'accepted',
          relation.createdAt,
          relation.updatedAt,
          requestedByMe,
        );
      } else {
        await _insertLocalRelation(
          db,
          fromId,
          toId,
          relation.id,
          'pending',
          relation.createdAt,
          relation.updatedAt,
          requestedByMe,
        );
      }
    }
  }

  Future<void> _insertLocalRelation(
    Database db,
    int fromId,
    int toId,
    String remoteId,
    String status,
    String createdAt,
    String updatedAt,
    bool requestedByMe,
  ) async {
    // Une amitié déjà acceptée ne doit jamais redevenir une demande en attente
    // si deux demandes croisées existent encore côté serveur.
    if (status != 'accepted') {
      final accepted = await db.query(
        'friendships',
        columns: ['user_id'],
        where:
            '((user_id = ? AND friend_id = ?) OR '
            '(user_id = ? AND friend_id = ?)) AND status = ?',
        whereArgs: [fromId, toId, toId, fromId, 'accepted'],
        limit: 1,
      );
      if (accepted.isNotEmpty) return;
    }
    final effectiveUpdatedAt = updatedAt.isEmpty ? createdAt : updatedAt;
    await db.insert('friendships', {
      'user_id': fromId,
      'friend_id': toId,
      'remote_id': remoteId,
      'status': status,
      'created_at': createdAt,
      'updated_at': effectiveUpdatedAt,
      'requested_by_me': requestedByMe ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<UserProfile?> _cacheRemoteProfileRow(
    Map<String, dynamic>? row, {
    required String fallbackId,
  }) async {
    if (row == null) return null;
    final normalized = Map<String, dynamic>.from(row)..['id'] = fallbackId;
    if (normalized['pseudo'] == null) return null;
    try {
      return await _cacheRemoteProfile(normalized);
    } on DatabaseException {
      return null;
    }
  }

  Future<UserProfile> _cacheRemoteProfile(Map<String, dynamic> row) async {
    final db = await _database.database;
    final remoteId = row['id'] as String;
    final local = await db.query(
      'profiles',
      where: 'supabase_user_id = ?',
      whereArgs: [remoteId],
      limit: 1,
    );
    if (local.isNotEmpty) {
      return _updateCachedRemoteProfile(db, local.first, row);
    }

    final profile = UserProfile(
      supabaseUserId: remoteId,
      pseudo: row['pseudo'] as String,
      passwordHash: '',
      passwordSalt: '',
      avatar: row['avatar'] as String?,
      bio: row['bio'] as String? ?? '',
      isPublic: row['is_public'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(row['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
    int id;
    try {
      id = await db.insert('profiles', profile.toMap());
    } on DatabaseException catch (error) {
      if (!error.isUniqueConstraintError()) rethrow;
      final matchingPseudo = await db.query(
        'profiles',
        where: 'pseudo = ? COLLATE NOCASE',
        whereArgs: [profile.pseudo],
        limit: 1,
      );
      if (matchingPseudo.isEmpty) rethrow;
      id = matchingPseudo.first['id'] as int;
      await db.update(
        'profiles',
        {'supabase_user_id': remoteId},
        where: 'id = ?',
        whereArgs: [id],
      );
      final linked = await db.query(
        'profiles',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      return _updateCachedRemoteProfile(db, linked.first, row);
    }
    return profile.copyWith(id: id);
  }

  Future<UserProfile> _updateCachedRemoteProfile(
    Database db,
    Map<String, Object?> localRow,
    Map<String, dynamic> remoteRow,
  ) async {
    final existing = UserProfile.fromMap(localRow);
    final updates = <String, Object?>{};
    if (remoteRow.containsKey('pseudo')) {
      updates['pseudo'] = remoteRow['pseudo'];
    }
    if (remoteRow.containsKey('avatar')) {
      updates['avatar'] = remoteRow['avatar'];
    }
    if (remoteRow.containsKey('bio')) {
      updates['bio'] = remoteRow['bio'] ?? '';
    }
    if (remoteRow.containsKey('is_public')) {
      updates['is_public'] = remoteRow['is_public'] == true ? 1 : 0;
    }
    if (remoteRow.containsKey('created_at')) {
      updates['created_at'] = remoteRow['created_at'];
    }
    if (updates.isNotEmpty && existing.id != null) {
      await db.update(
        'profiles',
        updates,
        where: 'id = ?',
        whereArgs: [existing.id],
      );
    }
    return UserProfile.fromMap({...localRow, ...updates});
  }
}

class _RemoteRelation {
  const _RemoteRelation({
    required this.id,
    required this.requesterId,
    required this.recipientId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.otherProfile,
  });

  final String id;
  final String requesterId;
  final String recipientId;
  final String status;
  final String createdAt;
  final String updatedAt;
  final Map<String, dynamic>? otherProfile;
}
