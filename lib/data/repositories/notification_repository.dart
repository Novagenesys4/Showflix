import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/app_notification.dart';

/// Notifications locales de l'application.
///
/// Elles sont générées à partir des amitiés synchronisées : une demande reçue,
/// une demande acceptée, etc. Toutes les données restent disponibles hors ligne.
class NotificationRepository {
  NotificationRepository(this._database);

  final AppDatabase _database;

  /// Durée pendant laquelle une acceptation est annoncée au demandeur.
  ///
  /// Ce délai évite de spammer l'utilisateur avec des amitiés acceptées avant
  /// l'arrivée du système de notifications.
  static const _acceptanceNotificationWindow = Duration(days: 14);

  Future<List<AppNotification>> getAll(int userId) async {
    final db = await _database.database;
    final rows = await db.query(
      'notifications',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(AppNotification.fromMap).toList();
  }

  Future<void> markAllRead(int userId) async {
    final db = await _database.database;
    await db.update(
      'notifications',
      {'is_read': 1},
      where: 'user_id = ? AND is_read = 0',
      whereArgs: [userId],
    );
  }

  Future<void> markRead(int notificationId) async {
    final db = await _database.database;
    await db.update(
      'notifications',
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [notificationId],
    );
  }

  /// Crée les notifications correspondant aux demandes d'ami reçues et aux
  /// demandes envoyées qui viennent d'être acceptées.
  ///
  /// La méthode est idempotente : chaque notification possède une clé de
  /// déduplication unique par utilisateur.
  Future<void> syncFriendNotifications(int userId) async {
    final db = await _database.database;

    // Le réglage « Notifications » du profil désactive la création de
    // nouvelles notifications ; celles déjà présentes restent consultables.
    final preferences = await db.query(
      'profiles',
      columns: ['notifications_enabled'],
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (preferences.isNotEmpty &&
        (preferences.first['notifications_enabled'] as int? ?? 1) == 0) {
      return;
    }

    final pendingRows = await db.rawQuery(
      '''SELECT f.remote_id AS friendship_remote_id,
                f.created_at AS friendship_created_at,
                p.id AS profile_id,
                p.pseudo AS profile_pseudo
         FROM friendships f
         INNER JOIN profiles p ON p.id = f.user_id
         WHERE f.friend_id = ? AND f.status = 'pending'
         ORDER BY f.created_at DESC''',
      [userId],
    );

    final pendingRemoteIds = <String>{};
    for (final row in pendingRows) {
      final remoteId = row['friendship_remote_id'] as String?;
      if (remoteId != null) pendingRemoteIds.add(remoteId);
      await _insertIfMissing(
        db,
        AppNotification(
          userId: userId,
          type: AppNotificationType.friendRequest,
          title: 'Nouvelle demande d’ami',
          body:
              '${row['profile_pseudo'] as String? ?? 'Un utilisateur'} '
              'souhaite vous ajouter en ami.',
          profileId: row['profile_id'] as int?,
          friendshipRemoteId: remoteId,
          dedupeKey: _dedupeKey(
            'friend_request',
            remoteId,
            row['profile_id'] as int?,
            row['friendship_created_at'] as String?,
          ),
          createdAt: _parseDate(row['friendship_created_at']),
        ),
      );
    }

    final acceptedRows = await db.rawQuery(
      '''SELECT f.remote_id AS friendship_remote_id,
                f.created_at AS friendship_created_at,
                f.updated_at AS friendship_updated_at,
                p.id AS profile_id,
                p.pseudo AS profile_pseudo
         FROM friendships f
         INNER JOIN profiles p ON p.id = f.friend_id
         WHERE f.user_id = ?
           AND f.status = 'accepted'
           AND f.requested_by_me = 1
         ORDER BY f.updated_at DESC''',
      [userId],
    );

    final now = DateTime.now();
    for (final row in acceptedRows) {
      final updatedAt = _parseDate(
        row['friendship_updated_at'] ?? row['friendship_created_at'],
      );
      if (now.difference(updatedAt) > _acceptanceNotificationWindow) continue;
      final remoteId = row['friendship_remote_id'] as String?;
      await _insertIfMissing(
        db,
        AppNotification(
          userId: userId,
          type: AppNotificationType.friendAccepted,
          title: 'Demande acceptée',
          body:
              '${row['profile_pseudo'] as String? ?? 'Un utilisateur'} '
              'a accepté votre demande d’ami.',
          profileId: row['profile_id'] as int?,
          friendshipRemoteId: remoteId,
          dedupeKey: _dedupeKey(
            'friend_accepted',
            remoteId,
            row['profile_id'] as int?,
            updatedAt.toIso8601String(),
          ),
          createdAt: updatedAt,
        ),
      );
    }

    // Une demande qui n'est plus en attente (acceptée, refusée ou annulée) ne
    // doit plus apparaître : l'utilisateur l'a déjà traitée, éventuellement
    // depuis un autre appareil.
    final staleRequests = await db.query(
      'notifications',
      columns: ['id', 'friendship_remote_id'],
      where: 'user_id = ? AND type = ?',
      whereArgs: [userId, AppNotificationType.friendRequest.value],
    );
    for (final stale in staleRequests) {
      final remoteId = stale['friendship_remote_id'] as String?;
      if (remoteId == null || pendingRemoteIds.contains(remoteId)) continue;
      await db.delete(
        'notifications',
        where: 'id = ?',
        whereArgs: [stale['id']],
      );
    }
  }

  Future<void> _insertIfMissing(
    Database db,
    AppNotification notification,
  ) async {
    await db.insert(
      'notifications',
      notification.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  String _dedupeKey(
    String prefix,
    String? remoteId,
    int? profileId,
    String? createdAt,
  ) {
    if (remoteId != null) return '$prefix:$remoteId';
    return '$prefix:${profileId ?? 0}:${createdAt ?? ''}';
  }

  DateTime _parseDate(Object? value) {
    if (value is DateTime) return value;
    return DateTime.tryParse(value as String? ?? '') ?? DateTime.now();
  }
}
