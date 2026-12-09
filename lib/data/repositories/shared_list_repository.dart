import 'dart:convert';

import '../database/app_database.dart';
import '../models/shared_list.dart';
import '../models/titre.dart';
import '../models/user_profile.dart';
import '../../services/supabase_sync_service.dart';
import 'titre_repository.dart';

class SharedListRepository {
  SharedListRepository(this._database, this._titres, [this._syncService]);

  final AppDatabase _database;
  final TitreRepository _titres;
  final SupabaseSyncService? _syncService;

  String get _selectBase => '''
    SELECT l.*, p.pseudo AS owner_pseudo, p.avatar AS owner_avatar,
      (SELECT COUNT(*) FROM shared_list_items i WHERE i.list_id = l.id) AS item_count
    FROM shared_lists l
    INNER JOIN profiles p ON p.id = l.owner_id
  ''';

  Future<List<SharedList>> getOwnLists(int ownerId) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '$_selectBase WHERE l.owner_id = ? ORDER BY l.created_at DESC',
      [ownerId],
    );
    return rows.map(SharedList.fromMap).toList();
  }

  Future<List<SharedList>> getSharedWithMe(int userId) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''$_selectBase
         WHERE l.is_public = 1
           AND l.owner_id != ?
           AND l.owner_id IN (
             SELECT friend_id FROM friendships WHERE user_id = ?
           )
         ORDER BY l.created_at DESC''',
      [userId, userId],
    );
    return rows.map(SharedList.fromMap).toList();
  }

  Future<List<SharedList>> getPublicListsByOwner(
    int ownerId, {
    bool includePrivate = false,
  }) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''$_selectBase
         WHERE l.owner_id = ? ${includePrivate ? '' : 'AND l.is_public = 1'}
         ORDER BY l.created_at DESC''',
      [ownerId],
    );
    return rows.map(SharedList.fromMap).toList();
  }

  Future<SharedList> create({
    required int ownerId,
    required String nom,
    String description = '',
    bool isPublic = true,
  }) async {
    final db = await _database.database;
    final list = SharedList(
      ownerId: ownerId,
      nom: nom.trim(),
      description: description.trim(),
      isPublic: isPublic,
      createdAt: DateTime.now(),
      modifiedAt: DateTime.now(),
    );
    final id = await db.insert('shared_lists', list.toMap());
    await _syncService?.syncUser(ownerId);
    return list.copyWith(id: id);
  }

  Future<void> update(SharedList list) async {
    if (list.id == null) return;
    final db = await _database.database;
    final values = list.toMap()
      ..remove('id')
      ..['modified_at'] = DateTime.now().toUtc().toIso8601String();
    await db.update(
      'shared_lists',
      values,
      where: 'id = ? AND owner_id = ?',
      whereArgs: [list.id, list.ownerId],
    );
    await _syncService?.syncUser(list.ownerId);
  }

  Future<void> delete(int id, int ownerId) async {
    final db = await _database.database;
    final lists = await db.query(
      'shared_lists',
      columns: ['remote_id'],
      where: 'id = ? AND owner_id = ?',
      whereArgs: [id, ownerId],
      limit: 1,
    );
    if (lists.isEmpty) return;
    final items = await db.query(
      'shared_list_items',
      columns: ['remote_id'],
      where: 'list_id = ?',
      whereArgs: [id],
    );
    for (final item in items) {
      await _syncService?.recordTombstone(
        entity: 'shared_list_items',
        remoteId: item['remote_id'] as String?,
        ownerLocalId: ownerId,
      );
    }
    await _syncService?.recordTombstone(
      entity: 'shared_lists',
      remoteId: lists.first['remote_id'] as String?,
      ownerLocalId: ownerId,
    );
    await db.delete(
      'shared_lists',
      where: 'id = ? AND owner_id = ?',
      whereArgs: [id, ownerId],
    );
    await _syncService?.syncUser(ownerId);
  }

  Future<SharedListDetail?> getDetail({
    required int listId,
    required int viewerId,
  }) async {
    final db = await _database.database;
    final rows = await db.rawQuery('$_selectBase WHERE l.id = ? LIMIT 1', [
      listId,
    ]);
    if (rows.isEmpty) return null;

    final list = SharedList.fromMap(rows.first);
    final ownerRows = await db.query(
      'profiles',
      where: 'id = ?',
      whereArgs: [list.ownerId],
      limit: 1,
    );
    if (ownerRows.isEmpty) return null;
    final owner = UserProfile.fromMap(ownerRows.first);

    final itemRows = await db.query(
      'shared_list_items',
      where: 'list_id = ?',
      whereArgs: [listId],
      orderBy: 'added_at DESC',
    );

    return SharedListDetail(
      list: list,
      owner: owner,
      items: itemRows.map(SharedListItem.fromMap).toList(),
      isOwner: list.ownerId == viewerId,
    );
  }

  Future<void> addTitre({required int listId, required Titre titre}) async {
    final db = await _database.database;
    final addedAt = DateTime.now().toUtc().toIso8601String();
    await db.insert('shared_list_items', {
      'list_id': listId,
      'data': jsonEncode(titre.toJson()),
      'added_at': addedAt,
      'modified_at': addedAt,
    });
    final lists = await db.query(
      'shared_lists',
      columns: ['owner_id'],
      where: 'id = ?',
      whereArgs: [listId],
      limit: 1,
    );
    if (lists.isNotEmpty) {
      await _syncService?.syncUser(lists.first['owner_id'] as int);
    }
  }

  Future<void> removeItem(int itemId) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''SELECT i.remote_id, l.owner_id FROM shared_list_items i
         INNER JOIN shared_lists l ON l.id = i.list_id
         WHERE i.id = ? LIMIT 1''',
      [itemId],
    );
    if (rows.isEmpty) return;
    final ownerId = rows.first['owner_id'] as int;
    await _syncService?.recordTombstone(
      entity: 'shared_list_items',
      remoteId: rows.first['remote_id'] as String?,
      ownerLocalId: ownerId,
    );
    await db.delete('shared_list_items', where: 'id = ?', whereArgs: [itemId]);
    await _syncService?.syncUser(ownerId);
  }

  Future<int> importAll({
    required SharedListDetail detail,
    required int userId,
  }) async {
    var imported = 0;
    for (final item in detail.items) {
      final added = await importItem(item.titre, userId);
      if (added) imported++;
    }
    return imported;
  }

  Future<bool> importItem(Titre source, int userId) {
    return _titres.importTitre(source, userId);
  }
}
