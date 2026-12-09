import 'package:http/http.dart' show ClientException;
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../database/app_database.dart';
import '../models/user_profile.dart';

class FriendRepository {
  FriendRepository(this._database, [this._supabase]);

  final AppDatabase _database;
  final supabase.SupabaseClient? _supabase;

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
    final db = await _database.database;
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
          'created_at': DateTime.now().toIso8601String(),
        },
        where: 'user_id = ? AND friend_id = ?',
        whereArgs: [userId, friendId],
      );
      await _syncRemote(userId);
      return;
    }
    await db.insert('friendships', {
      'user_id': userId,
      'friend_id': friendId,
      'status': 'pending',
      'created_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    await _syncRemote(userId);
  }

  Future<void> acceptFriendRequest(int userId, int requesterId) async {
    final db = await _database.database;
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
        {'status': 'accepted'},
        where: 'user_id = ? AND friend_id = ?',
        whereArgs: [requesterId, userId],
      );
      await txn.insert('friendships', {
        'user_id': userId,
        'friend_id': requesterId,
        'remote_id': row['remote_id'],
        'status': 'accepted',
        'created_at': row['created_at'],
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
    await _syncRemote(userId);
  }

  Future<void> declineFriendRequest(int userId, int requesterId) async {
    final db = await _database.database;
    await db.update(
      'friendships',
      {'status': 'removed'},
      where: 'user_id = ? AND friend_id = ? AND status = ?',
      whereArgs: [requesterId, userId, 'pending'],
    );
    await _syncRemote(userId);
  }

  Future<void> removeFriend(int userId, int friendId) async {
    final db = await _database.database;
    await db.update(
      'friendships',
      {'status': 'removed'},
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

  Future<void> _syncRemote(int userId) async {
    final client = _supabase;
    if (client == null) return;
    final db = await _database.database;
    final current = await getProfile(userId);
    final remoteId = current?.supabaseUserId;
    if (remoteId == null) return;

    try {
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
          {'status': 'pending'},
          where:
              '(user_id = ? AND friend_id = ?) OR '
              '(user_id = ? AND friend_id = ?)',
          whereArgs: [userId, friendId, friendId, userId],
        );
      }

      final pending = await db.query(
        'friendships',
        where: 'user_id = ? AND status = ?',
        whereArgs: [userId, 'pending'],
      );
      for (final relation in pending) {
        final friend = await getProfile(relation['friend_id'] as int);
        final friendRemoteId = friend?.supabaseUserId;
        if (friendRemoteId == null) continue;
        var relationId = relation['remote_id'] as String?;
        if (relationId == null) {
          final existing = await client
              .from('friendships')
              .select('id')
              .eq('requester_id', remoteId)
              .eq('recipient_id', friendRemoteId)
              .maybeSingle();
          if (existing != null) {
            relationId = existing['id'] as String;
          } else {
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
          }
          await db.update(
            'friendships',
            {'remote_id': relationId},
            where: 'user_id = ? AND friend_id = ?',
            whereArgs: [userId, relation['friend_id']],
          );
        }
      }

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

      final removed = await db.query(
        'friendships',
        where:
            'status = ? AND remote_id IS NOT NULL '
            'AND (user_id = ? OR friend_id = ?)',
        whereArgs: ['removed', userId, userId],
      );
      final removedIds = removed
          .map((row) => row['remote_id'] as String)
          .toSet();
      for (final id in removedIds) {
        await client.from('friendships').delete().eq('id', id);
      }

      final outgoing = await client
          .from('friendships')
          .select()
          .eq('requester_id', remoteId);
      final incoming = await client
          .from('friendships')
          .select()
          .eq('recipient_id', remoteId);
      final remoteRows = <String, Map<String, dynamic>>{
        for (final row in outgoing) row['id'] as String: row,
        for (final row in incoming) row['id'] as String: row,
      };
      final localCloudRows = await db.query(
        'friendships',
        where:
            'remote_id IS NOT NULL AND (user_id = ? OR friend_id = ?) '
            'AND status IN (?, ?)',
        whereArgs: [userId, userId, 'pending', 'accepted'],
      );
      final remoteIds = remoteRows.keys.toSet();
      for (final relation in localCloudRows) {
        final relationId = relation['remote_id'] as String;
        if (!remoteIds.contains(relationId)) {
          await db.update(
            'friendships',
            {'status': 'removed'},
            where: 'remote_id = ?',
            whereArgs: [relationId],
          );
        }
      }

      for (final row in remoteRows.values) {
        final requester = row['requester_id'] as String;
        final recipient = row['recipient_id'] as String;
        final otherRemoteId = requester == remoteId ? recipient : requester;
        final friend = await _findOrCreateRemoteProfile(otherRemoteId);
        if (friend?.id == null) continue;
        final fromId = requester == remoteId ? userId : friend!.id!;
        final toId = requester == remoteId ? friend!.id! : userId;
        if (row['status'] == 'accepted') {
          await _insertLocalRelation(
            db,
            fromId,
            toId,
            row['id'] as String,
            'accepted',
            row['created_at'] as String,
          );
          await _insertLocalRelation(
            db,
            toId,
            fromId,
            row['id'] as String,
            'accepted',
            row['created_at'] as String,
          );
        } else {
          await _insertLocalRelation(
            db,
            fromId,
            toId,
            row['id'] as String,
            'pending',
            row['created_at'] as String,
          );
        }
      }
    } on supabase.AuthRetryableFetchException {
      return;
    } on ClientException {
      return;
    }
  }

  Future<void> _insertLocalRelation(
    Database db,
    int fromId,
    int toId,
    String remoteId,
    String status,
    String createdAt,
  ) async {
    await db.insert('friendships', {
      'user_id': fromId,
      'friend_id': toId,
      'remote_id': remoteId,
      'status': status,
      'created_at': createdAt,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<UserProfile?> _findOrCreateRemoteProfile(String remoteId) async {
    final db = await _database.database;
    final row = await _supabase!
        .from('profiles')
        .select()
        .eq('id', remoteId)
        .maybeSingle();
    if (row == null) return null;
    final local = await db.query(
      'profiles',
      where: 'supabase_user_id = ?',
      whereArgs: [remoteId],
      limit: 1,
    );
    if (local.isNotEmpty) {
      return _updateCachedRemoteProfile(db, local.first, row);
    }
    return _cacheRemoteProfile(row);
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
