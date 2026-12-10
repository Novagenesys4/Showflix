import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' show ClientException;
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../data/database/app_database.dart';
import '../data/models/titre.dart';
import '../data/models/user_profile.dart';

class SupabaseSyncService {
  SupabaseSyncService(this._database, this._client);

  final AppDatabase _database;
  final supabase.SupabaseClient? _client;
  final Map<int, Future<void>> _inProgress = {};

  Future<void> syncUser(int localUserId) async {
    final existingSync = _inProgress[localUserId];
    if (existingSync != null) return existingSync;
    final sync = _performSync(localUserId);
    _inProgress[localUserId] = sync;
    try {
      await sync;
    } finally {
      _inProgress.remove(localUserId);
    }
  }

  Future<void> _performSync(int localUserId) async {
    final client = _client;
    if (client == null) return;
    final db = await _database.database;
    final profileRows = await db.query(
      'profiles',
      where: 'id = ?',
      whereArgs: [localUserId],
      limit: 1,
    );
    if (profileRows.isEmpty) return;
    final profile = UserProfile.fromMap(profileRows.first);
    final ownerId = profile.supabaseUserId;
    if (ownerId == null || client.auth.currentUser?.id != ownerId) return;

    try {
      await _flushTombstones(db, client);
      await _syncTitles(db, client, localUserId, ownerId);
      await _syncLists(db, client, localUserId, ownerId);
    } on supabase.AuthRetryableFetchException {
      return;
    } on ClientException {
      return;
    }
  }

  Future<void> recordTombstone({
    required String entity,
    required String? remoteId,
    required int ownerLocalId,
  }) async {
    if (remoteId == null) return;
    final db = await _database.database;
    final owners = await db.query(
      'profiles',
      columns: ['supabase_user_id'],
      where: 'id = ?',
      whereArgs: [ownerLocalId],
      limit: 1,
    );
    if (owners.isEmpty) return;
    final ownerId = owners.first['supabase_user_id'] as String?;
    if (ownerId == null) return;
    await db.insert('sync_tombstones', {
      'entity': entity,
      'remote_id': remoteId,
      'owner_remote_id': ownerId,
      'deleted_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> _flushTombstones(
    Database db,
    supabase.SupabaseClient client,
  ) async {
    final tombstones = await db.query('sync_tombstones', orderBy: 'id ASC');
    for (final tombstone in tombstones) {
      final entity = tombstone['entity'] as String;
      final remoteId = tombstone['remote_id'] as String;
      final deletedAt = tombstone['deleted_at'] as String;
      final ownerId = tombstone['owner_remote_id'] as String;
      final update = client
          .from(entity)
          .update({'deleted_at': deletedAt, 'client_updated_at': deletedAt})
          .eq('id', remoteId);
      if (entity == 'shared_list_items') {
        await update;
      } else {
        await update.eq('owner_id', ownerId);
      }
      await db.delete(
        'sync_tombstones',
        where: 'id = ?',
        whereArgs: [tombstone['id']],
      );
    }
  }

  Future<void> _syncTitles(
    Database db,
    supabase.SupabaseClient client,
    int localUserId,
    String ownerId,
  ) async {
    final remoteRows = await client.from('titles').select();
    final remoteById = {for (final row in remoteRows) row['id'] as String: row};
    final localRows = await db.query(
      'titres',
      where: 'user_id = ?',
      whereArgs: [localUserId],
    );

    for (final local in localRows) {
      final remoteId = local['remote_id'] as String?;
      final modifiedAt = _date(local['modified_at']);
      final remote = remoteId == null ? null : remoteById[remoteId];
      if (remote != null &&
          _date(remote['client_updated_at']).isAfter(modifiedAt)) {
        await _applyRemoteTitle(db, remote, localUserId);
        continue;
      }

      final data = Map<String, Object?>.from(Titre.fromMap(local).toJson());
      final imagePath = data['image_path'] as String?;
      if (imagePath != null &&
          !imagePath.startsWith('http') &&
          !imagePath.startsWith('assets/')) {
        data['image_path'] = null;
      }
      final payload = {
        'id': ?remoteId,
        'owner_id': ownerId,
        'data': data,
        'client_updated_at': modifiedAt.toUtc().toIso8601String(),
        'deleted_at': null,
      };
      if (remoteId == null || remote == null) {
        final created = await client
            .from('titles')
            .insert(payload)
            .select('id')
            .single();
        await db.update(
          'titres',
          {'remote_id': created['id']},
          where: 'id = ?',
          whereArgs: [local['id']],
        );
      } else if (modifiedAt.isAfter(_date(remote['client_updated_at']))) {
        await client.from('titles').update(payload).eq('id', remoteId);
      }
    }

    final refreshed = await client.from('titles').select();
    for (final row in refreshed) {
      final titleOwnerId = row['owner_id'] as String;
      final localOwnerId = await _localProfileId(db, client, titleOwnerId);
      if (localOwnerId == null) continue;
      if (row['deleted_at'] != null) {
        await db.delete(
          'titres',
          where: 'remote_id = ?',
          whereArgs: [row['id']],
        );
      } else {
        await _applyRemoteTitle(db, row, localOwnerId);
      }
    }
  }

  /// Applique une ligne `titles` distante à la base locale.
  ///
  /// Visible pour les tests : vérifie que l'affiche locale survit à la
  /// synchronisation.
  @visibleForTesting
  Future<void> applyRemoteTitle(
    Database db,
    Map<String, dynamic> row,
    int localUserId,
  ) => _applyRemoteTitle(db, row, localUserId);

  Future<void> _applyRemoteTitle(
    Database db,
    Map<String, dynamic> row,
    int localUserId,
  ) async {
    if (row['deleted_at'] != null) {
      await db.delete('titres', where: 'remote_id = ?', whereArgs: [row['id']]);
      return;
    }
    final data = row['data'];
    if (data is! Map) {
      throw const FormatException('Données de titre Supabase invalides.');
    }
    final existing = await db.query(
      'titres',
      where: 'remote_id = ?',
      whereArgs: [row['id']],
      limit: 1,
    );
    if (existing.isNotEmpty &&
        !_date(row['client_updated_at'])
            .isAfter(_date(existing.first['modified_at']))) {
      // La version locale est au moins aussi récente : ne pas l'écraser.
      return;
    }
    // Un chemin d'affiche local n'est jamais envoyé à Supabase (il ne serait
    // valide que sur cet appareil). On conserve donc l'affiche déjà
    // téléchargée localement au lieu de l'effacer à chaque synchronisation.
    final remoteImage = _usableImagePath(data['image_path'] as String?);
    final localImage = existing.isEmpty
        ? null
        : (existing.first['image_path'] as String?)?.trim();
    final title = Titre.fromJson(Map<String, Object?>.from(data)).copyWith(
      userId: localUserId,
      imagePath: (localImage != null && localImage.isNotEmpty)
          ? localImage
          : remoteImage,
    );
    final values = title.toMap()
      ..remove('id')
      ..['remote_id'] = row['id']
      ..['modified_at'] = _date(row['client_updated_at']).toIso8601String();
    if (existing.isEmpty) {
      await db.insert('titres', values);
    } else {
      await db.update(
        'titres',
        values,
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }
  }

  Future<void> _syncLists(
    Database db,
    supabase.SupabaseClient client,
    int localUserId,
    String ownerId,
  ) async {
    final remoteRows = await client.from('shared_lists').select();
    final remoteById = {for (final row in remoteRows) row['id'] as String: row};
    final localRows = await db.query(
      'shared_lists',
      where: 'owner_id = ?',
      whereArgs: [localUserId],
    );
    for (final local in localRows) {
      final remoteId = local['remote_id'] as String?;
      final modifiedAt = _date(local['modified_at']);
      final remote = remoteId == null ? null : remoteById[remoteId];
      if (remote != null &&
          _date(remote['client_updated_at']).isAfter(modifiedAt)) {
        await _applyRemoteList(db, remote, localUserId);
      } else {
        final payload = {
          'id': ?remoteId,
          'owner_id': ownerId,
          'name': local['nom'],
          'description': local['description'],
          'is_public': local['is_public'] == 1,
          'client_updated_at': modifiedAt.toUtc().toIso8601String(),
          'deleted_at': null,
        };
        if (remoteId == null || remote == null) {
          final created = await client
              .from('shared_lists')
              .insert(payload)
              .select('id, share_token')
              .single();
          await db.update(
            'shared_lists',
            {'remote_id': created['id'], 'share_token': created['share_token']},
            where: 'id = ?',
            whereArgs: [local['id']],
          );
        } else if (modifiedAt.isAfter(_date(remote['client_updated_at']))) {
          await client.from('shared_lists').update(payload).eq('id', remoteId);
        }
      }
    }

    final refreshedLists = await client.from('shared_lists').select();
    for (final row in refreshedLists) {
      final listOwnerId = row['owner_id'] as String;
      final localOwnerId = await _localProfileId(db, client, listOwnerId);
      if (localOwnerId == null) continue;
      if (row['deleted_at'] != null) {
        await db.delete(
          'shared_lists',
          where: 'remote_id = ?',
          whereArgs: [row['id']],
        );
      } else {
        await _applyRemoteList(db, row, localOwnerId);
      }
    }

    final remoteItems = await client.from('shared_list_items').select();
    final localItems = await db.rawQuery(
      '''SELECT i.*, l.owner_id AS local_owner_id, l.remote_id AS remote_list_id
         FROM shared_list_items i
         INNER JOIN shared_lists l ON l.id = i.list_id
         WHERE l.owner_id = ?''',
      [localUserId],
    );
    final remoteItemsById = {
      for (final row in remoteItems) row['id'] as String: row,
    };
    for (final local in localItems) {
      final remoteId = local['remote_id'] as String?;
      final modifiedAt = _date(local['modified_at']);
      final remote = remoteId == null ? null : remoteItemsById[remoteId];
      if (remote != null &&
          _date(remote['client_updated_at']).isAfter(modifiedAt)) {
        await _applyRemoteItem(db, remote);
        continue;
      }
      final remoteListId = local['remote_list_id'] as String?;
      if (remoteListId == null) continue;
      final data = _cleanSnapshot(local['data'] as String);
      final payload = {
        'id': ?remoteId,
        'list_id': remoteListId,
        'data': data,
        'added_at': local['added_at'],
        'client_updated_at': modifiedAt.toUtc().toIso8601String(),
        'deleted_at': null,
      };
      if (remoteId == null || remote == null) {
        final created = await client
            .from('shared_list_items')
            .insert(payload)
            .select('id')
            .single();
        await db.update(
          'shared_list_items',
          {'remote_id': created['id']},
          where: 'id = ?',
          whereArgs: [local['id']],
        );
      } else if (modifiedAt.isAfter(_date(remote['client_updated_at']))) {
        await client
            .from('shared_list_items')
            .update(payload)
            .eq('id', remoteId);
      }
    }

    final refreshedItems = await client.from('shared_list_items').select();
    for (final row in refreshedItems) {
      if (row['deleted_at'] != null) {
        await db.delete(
          'shared_list_items',
          where: 'remote_id = ?',
          whereArgs: [row['id']],
        );
      } else {
        await _applyRemoteItem(db, row);
      }
    }
  }

  Future<void> _applyRemoteList(
    Database db,
    Map<String, dynamic> row,
    int localOwnerId,
  ) async {
    if (row['deleted_at'] != null) {
      await db.delete(
        'shared_lists',
        where: 'remote_id = ?',
        whereArgs: [row['id']],
      );
      return;
    }
    final values = {
      'owner_id': localOwnerId,
      'nom': row['name'],
      'description': row['description'] ?? '',
      'is_public': row['is_public'] == true ? 1 : 0,
      'created_at': row['created_at'],
      'remote_id': row['id'],
      'share_token': row['share_token'],
      'modified_at': _date(row['client_updated_at']).toIso8601String(),
    };
    final existing = await db.query(
      'shared_lists',
      where: 'remote_id = ?',
      whereArgs: [row['id']],
      limit: 1,
    );
    if (existing.isEmpty) {
      await db.insert('shared_lists', values);
    } else {
      await db.update(
        'shared_lists',
        values,
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }
  }

  Future<void> _applyRemoteItem(Database db, Map<String, dynamic> row) async {
    if (row['deleted_at'] != null) {
      await db.delete(
        'shared_list_items',
        where: 'remote_id = ?',
        whereArgs: [row['id']],
      );
      return;
    }
    final localLists = await db.query(
      'shared_lists',
      where: 'remote_id = ?',
      whereArgs: [row['list_id']],
      limit: 1,
    );
    if (localLists.isEmpty) return;
    final snapshot = row['data'];
    if (snapshot is! Map) {
      throw const FormatException('Élément de liste Supabase invalide.');
    }
    final value = jsonEncode(_cleanSnapshotMap(snapshot));
    final values = {
      'list_id': localLists.first['id'],
      'data': value,
      'added_at': row['added_at'] ?? row['client_updated_at'],
      'remote_id': row['id'],
      'modified_at': _date(row['client_updated_at']).toIso8601String(),
    };
    final existing = await db.query(
      'shared_list_items',
      where: 'remote_id = ?',
      whereArgs: [row['id']],
      limit: 1,
    );
    if (existing.isEmpty) {
      await db.insert('shared_list_items', values);
    } else {
      await db.update(
        'shared_list_items',
        values,
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }
  }

  Future<int?> _localProfileId(
    Database db,
    supabase.SupabaseClient client,
    String remoteUserId,
  ) async {
    final local = await db.query(
      'profiles',
      columns: ['id'],
      where: 'supabase_user_id = ?',
      whereArgs: [remoteUserId],
      limit: 1,
    );
    if (local.isNotEmpty) return local.first['id'] as int;
    final row = await client
        .from('profiles')
        .select()
        .eq('id', remoteUserId)
        .maybeSingle();
    if (row == null) return null;
    final duplicate = await db.query(
      'profiles',
      where: 'pseudo = ? COLLATE NOCASE',
      whereArgs: [row['pseudo']],
      limit: 1,
    );
    if (duplicate.isNotEmpty) {
      final localId = duplicate.first['id'] as int;
      final existingRemoteId = duplicate.first['supabase_user_id'] as String?;
      if (existingRemoteId == null) {
        await db.update(
          'profiles',
          {'supabase_user_id': remoteUserId},
          where: 'id = ?',
          whereArgs: [localId],
        );
        return localId;
      }
      return existingRemoteId == remoteUserId ? localId : null;
    }
    final profile = UserProfile(
      supabaseUserId: remoteUserId,
      pseudo: row['pseudo'] as String,
      passwordHash: '',
      passwordSalt: '',
      avatar: _usableAvatar(row['avatar'] as String?),
      bio: row['bio'] as String? ?? '',
      isPublic: row['is_public'] as bool? ?? true,
      createdAt: _date(row['created_at']),
    );
    try {
      return await db.insert('profiles', profile.toMap());
    } on DatabaseException catch (error) {
      if (!error.isUniqueConstraintError()) rethrow;
      rethrow;
    }
  }

  Map<String, Object?> _cleanSnapshot(String value) {
    final decoded = jsonDecode(value);
    if (decoded is! Map) {
      throw const FormatException('Élément local de liste invalide.');
    }
    return _cleanSnapshotMap(decoded);
  }

  Map<String, Object?> _cleanSnapshotMap(Map value) {
    final snapshot = Map<String, Object?>.from(value);
    final imagePath = snapshot['image_path'] as String?;
    if (imagePath != null &&
        !imagePath.startsWith('http') &&
        !imagePath.startsWith('assets/')) {
      snapshot['image_path'] = null;
    }
    return snapshot;
  }

  String? _usableImagePath(String? path) {
    if (path == null || path.startsWith('http') || path.startsWith('assets/')) {
      return path;
    }
    return null;
  }

  String? _usableAvatar(String? path) => _usableImagePath(path);

  DateTime _date(Object? value) {
    return DateTime.tryParse(value as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }
}
