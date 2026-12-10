import 'package:flutter/foundation.dart';

/// Types de notifications affichées dans l'application.
enum AppNotificationType {
  friendRequest('friend_request'),
  friendAccepted('friend_accepted'),
  sharedList('shared_list'),
  info('info');

  const AppNotificationType(this.value);

  final String value;

  static AppNotificationType fromValue(String? value) {
    for (final type in AppNotificationType.values) {
      if (type.value == value) return type;
    }
    return AppNotificationType.info;
  }
}

/// Notification locale, rattachée au profil connecté sur cet appareil.
@immutable
class AppNotification {
  const AppNotification({
    this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.profileId,
    this.friendshipRemoteId,
    required this.dedupeKey,
    this.isRead = false,
    required this.createdAt,
  });

  final int? id;
  final int userId;
  final AppNotificationType type;
  final String title;
  final String body;

  /// Profil local concerné (auteur de la demande, ami, etc.).
  final int? profileId;

  /// Identifiant de la relation Supabase, utilisé pour dédupliquer.
  final String? friendshipRemoteId;
  final String dedupeKey;
  final bool isRead;
  final DateTime createdAt;

  bool get isFriendRequest => type == AppNotificationType.friendRequest;

  AppNotification copyWith({
    int? id,
    AppNotificationType? type,
    String? title,
    String? body,
    int? profileId,
    String? friendshipRemoteId,
    String? dedupeKey,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      profileId: profileId ?? this.profileId,
      friendshipRemoteId: friendshipRemoteId ?? this.friendshipRemoteId,
      dedupeKey: dedupeKey ?? this.dedupeKey,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'type': type.value,
      'title': title,
      'body': body,
      'profile_id': profileId,
      'friendship_remote_id': friendshipRemoteId,
      'dedupe_key': dedupeKey,
      'is_read': isRead ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AppNotification.fromMap(Map<String, Object?> map) {
    return AppNotification(
      id: map['id'] as int?,
      userId: map['user_id'] as int? ?? 0,
      type: AppNotificationType.fromValue(map['type'] as String?),
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      profileId: map['profile_id'] as int?,
      friendshipRemoteId: map['friendship_remote_id'] as String?,
      dedupeKey: map['dedupe_key'] as String? ?? '',
      isRead: (map['is_read'] as int? ?? 0) == 1,
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
