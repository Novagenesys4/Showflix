import 'package:flutter/material.dart';

/// Profil mis en cache localement, associé à un compte Supabase si disponible.
@immutable
class UserProfile {
  const UserProfile({
    this.id,
    this.supabaseUserId,
    required this.pseudo,
    required this.passwordHash,
    required this.passwordSalt,
    this.rememberMe = false,
    this.avatar,
    this.bio = '',
    this.isPublic = true,
    this.notificationsEnabled = true,
    this.autoplayTrailers = false,
    this.darkMode = true,
    required this.createdAt,
  });

  final int? id;
  final String? supabaseUserId;
  final String pseudo;
  final String passwordHash;
  final String passwordSalt;
  final bool rememberMe;

  /// Chemin d'un asset (`assets/avatars/...`) ou d'un fichier local.
  final String? avatar;
  final String bio;
  final bool isPublic;
  final bool notificationsEnabled;
  final bool autoplayTrailers;
  final bool darkMode;
  final DateTime createdAt;

  String get initials {
    final trimmed = pseudo.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed.substring(0, 1).toUpperCase();
  }

  String get memberSinceLabel => 'Membre depuis ${createdAt.year}';

  UserProfile copyWith({
    int? id,
    String? supabaseUserId,
    String? pseudo,
    String? passwordHash,
    String? passwordSalt,
    bool? rememberMe,
    Object? avatar = _unset,
    String? bio,
    bool? isPublic,
    bool? notificationsEnabled,
    bool? autoplayTrailers,
    bool? darkMode,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      supabaseUserId: supabaseUserId ?? this.supabaseUserId,
      pseudo: pseudo ?? this.pseudo,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      rememberMe: rememberMe ?? this.rememberMe,
      avatar: avatar == _unset ? this.avatar : avatar as String?,
      bio: bio ?? this.bio,
      isPublic: isPublic ?? this.isPublic,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      autoplayTrailers: autoplayTrailers ?? this.autoplayTrailers,
      darkMode: darkMode ?? this.darkMode,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'supabase_user_id': supabaseUserId,
      'pseudo': pseudo,
      'password_hash': passwordHash,
      'password_salt': passwordSalt,
      'remember_me': rememberMe ? 1 : 0,
      'avatar': avatar,
      'bio': bio,
      'is_public': isPublic ? 1 : 0,
      'notifications_enabled': notificationsEnabled ? 1 : 0,
      'autoplay_trailers': autoplayTrailers ? 1 : 0,
      'dark_mode': darkMode ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory UserProfile.fromMap(Map<String, Object?> map) {
    return UserProfile(
      id: map['id'] as int?,
      supabaseUserId: map['supabase_user_id'] as String?,
      pseudo: map['pseudo'] as String? ?? '',
      passwordHash: map['password_hash'] as String? ?? '',
      passwordSalt: map['password_salt'] as String? ?? '',
      rememberMe: (map['remember_me'] as int? ?? 0) == 1,
      avatar: map['avatar'] as String?,
      bio: map['bio'] as String? ?? '',
      isPublic: (map['is_public'] as int? ?? 1) == 1,
      notificationsEnabled: (map['notifications_enabled'] as int? ?? 1) == 1,
      autoplayTrailers: (map['autoplay_trailers'] as int? ?? 0) == 1,
      darkMode: (map['dark_mode'] as int? ?? 1) == 1,
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static const _unset = Object();
}
