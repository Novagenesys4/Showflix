import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'titre.dart';
import 'user_profile.dart';

@immutable
class SharedList {
  const SharedList({
    this.id,
    required this.ownerId,
    required this.nom,
    this.description = '',
    this.isPublic = true,
    required this.createdAt,
    this.ownerPseudo,
    this.ownerAvatar,
    this.itemCount = 0,
    this.remoteId,
    this.shareToken,
    this.modifiedAt,
  });

  final int? id;
  final int ownerId;
  final String nom;
  final String description;
  final bool isPublic;
  final DateTime createdAt;
  final String? ownerPseudo;
  final String? ownerAvatar;
  final int itemCount;
  final String? remoteId;
  final String? shareToken;
  final DateTime? modifiedAt;

  SharedList copyWith({
    int? id,
    int? ownerId,
    String? nom,
    String? description,
    bool? isPublic,
    DateTime? createdAt,
    String? ownerPseudo,
    String? ownerAvatar,
    int? itemCount,
    String? remoteId,
    String? shareToken,
    DateTime? modifiedAt,
  }) {
    return SharedList(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      nom: nom ?? this.nom,
      description: description ?? this.description,
      isPublic: isPublic ?? this.isPublic,
      createdAt: createdAt ?? this.createdAt,
      ownerPseudo: ownerPseudo ?? this.ownerPseudo,
      ownerAvatar: ownerAvatar ?? this.ownerAvatar,
      itemCount: itemCount ?? this.itemCount,
      remoteId: remoteId ?? this.remoteId,
      shareToken: shareToken ?? this.shareToken,
      modifiedAt: modifiedAt ?? this.modifiedAt,
    );
  }

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'owner_id': ownerId,
    'nom': nom,
    'description': description,
    'is_public': isPublic ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
    'remote_id': remoteId,
    'share_token': shareToken,
    'modified_at': (modifiedAt ?? createdAt).toIso8601String(),
  };

  factory SharedList.fromMap(Map<String, Object?> map) {
    return SharedList(
      id: map['id'] as int?,
      ownerId: map['owner_id'] as int? ?? 0,
      nom: map['nom'] as String? ?? '',
      description: map['description'] as String? ?? '',
      isPublic: (map['is_public'] as int? ?? 1) == 1,
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      ownerPseudo: map['owner_pseudo'] as String?,
      ownerAvatar: map['owner_avatar'] as String?,
      itemCount: (map['item_count'] as num?)?.toInt() ?? 0,
      remoteId: map['remote_id'] as String?,
      shareToken: map['share_token'] as String?,
      modifiedAt: DateTime.tryParse(map['modified_at'] as String? ?? ''),
    );
  }
}

@immutable
class SharedListItem {
  const SharedListItem({
    this.id,
    required this.listId,
    required this.titre,
    required this.addedAt,
  });

  final int? id;
  final int listId;
  final Titre titre;
  final DateTime addedAt;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'list_id': listId,
    'data': jsonEncode(titre.toJson()),
    'added_at': addedAt.toIso8601String(),
  };

  factory SharedListItem.fromMap(Map<String, Object?> map) {
    Titre titre;
    try {
      final decoded = jsonDecode(map['data'] as String? ?? '{}');
      titre = Titre.fromJson(
        decoded is Map<String, dynamic> ? decoded : <String, dynamic>{},
      );
    } catch (_) {
      titre = Titre(
        userId: 0,
        nom: 'Titre indisponible',
        type: TitreType.film,
        genres: const [],
        annee: 0,
        duree: 0,
        plateforme: 'Autre',
        dateAjout: DateTime.now(),
      );
    }
    return SharedListItem(
      id: map['id'] as int?,
      listId: map['list_id'] as int? ?? 0,
      titre: titre,
      addedAt:
          DateTime.tryParse(map['added_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

@immutable
class SharedListDetail {
  const SharedListDetail({
    required this.list,
    required this.owner,
    required this.items,
    required this.isOwner,
  });

  final SharedList list;
  final UserProfile owner;
  final List<SharedListItem> items;
  final bool isOwner;
}
