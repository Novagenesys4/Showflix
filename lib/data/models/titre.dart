import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/formatters.dart';

enum TitreType {
  film('Film', 'movie'),
  serie('Série', 'tv');

  const TitreType(this.label, this.tmdbValue);

  final String label;
  final String tmdbValue;

  static TitreType fromDb(String? value) {
    return value == 'serie' || value == 'Série' || value == 'tv'
        ? TitreType.serie
        : TitreType.film;
  }

  static TitreType fromTmdb(String? value) {
    return value == 'tv' ? TitreType.serie : TitreType.film;
  }
}

const kGenres = <String>[
  'Action',
  'Animation',
  'Aventure',
  'Comédie',
  'Crime',
  'Documentaire',
  'Drame',
  'Famille',
  'Fantastique',
  'Guerre',
  'Histoire',
  'Horreur',
  'Musique',
  'Mystère',
  'Romance',
  'Science-Fiction',
  'Thriller',
  'Western',
];

const kPlatforms = <String>[
  'Netflix',
  'Prime Video',
  'Disney+',
  'Canal+',
  'Apple TV+',
  'Max',
  'Paramount+',
  'Arte',
  'OCS',
  'MUBI',
  'Autre',
];

/// Un film ou une série de la cinémathèque personnelle.
@immutable
class Titre {
  const Titre({
    this.id,
    required this.userId,
    required this.nom,
    required this.type,
    required this.genres,
    required this.annee,
    required this.duree,
    required this.plateforme,
    this.realisateur = '',
    this.acteurs = '',
    this.synopsis = '',
    this.saison,
    this.episode,
    this.vu = false,
    this.note,
    this.dateVisionnage,
    this.imagePath,
    this.tmdbId,
    required this.dateAjout,
  });

  final int? id;
  final int userId;
  final String nom;
  final TitreType type;
  final List<String> genres;
  final int annee;
  final int duree;
  final String plateforme;
  final String realisateur;
  final String acteurs;
  final String synopsis;
  final int? saison;
  final int? episode;
  final bool vu;
  final double? note;
  final DateTime? dateVisionnage;
  final String? imagePath;
  final int? tmdbId;
  final DateTime dateAjout;

  bool get isSerie => type == TitreType.serie;

  String get typeLabel => type.label;

  String get genreLabel => genres.join(' · ');

  String get durationLabel => formatDuration(duree);

  String get ratingLabel => note == null ? '—' : formatNote(note);

  String get progressLabel {
    if (!isSerie) return typeLabel;
    if (saison == null) return typeLabel;
    final episodePart = episode == null ? '' : ' · Ép.$episode';
    return 'S$saison$episodePart';
  }

  String get badgeLabel => isSerie ? progressLabel : typeLabel;

  String get subtitle {
    final parts = <String>[
      if (genres.isNotEmpty) genreLabel,
      annee.toString(),
      durationLabel,
    ];
    return parts.join(' · ');
  }

  Titre copyWith({
    int? id,
    int? userId,
    String? nom,
    TitreType? type,
    List<String>? genres,
    int? annee,
    int? duree,
    String? plateforme,
    String? realisateur,
    String? acteurs,
    String? synopsis,
    Object? saison = _unset,
    Object? episode = _unset,
    bool? vu,
    Object? note = _unset,
    Object? dateVisionnage = _unset,
    Object? imagePath = _unset,
    Object? tmdbId = _unset,
    DateTime? dateAjout,
  }) {
    return Titre(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nom: nom ?? this.nom,
      type: type ?? this.type,
      genres: genres ?? this.genres,
      annee: annee ?? this.annee,
      duree: duree ?? this.duree,
      plateforme: plateforme ?? this.plateforme,
      realisateur: realisateur ?? this.realisateur,
      acteurs: acteurs ?? this.acteurs,
      synopsis: synopsis ?? this.synopsis,
      saison: saison == _unset ? this.saison : saison as int?,
      episode: episode == _unset ? this.episode : episode as int?,
      vu: vu ?? this.vu,
      note: note == _unset ? this.note : note as double?,
      dateVisionnage: dateVisionnage == _unset
          ? this.dateVisionnage
          : dateVisionnage as DateTime?,
      imagePath: imagePath == _unset ? this.imagePath : imagePath as String?,
      tmdbId: tmdbId == _unset ? this.tmdbId : tmdbId as int?,
      dateAjout: dateAjout ?? this.dateAjout,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'nom': nom,
      'type': type.name,
      'genres': jsonEncode(genres),
      'annee': annee,
      'duree': duree,
      'plateforme': plateforme,
      'realisateur': realisateur,
      'acteurs': acteurs,
      'synopsis': synopsis,
      'saison': saison,
      'episode': episode,
      'vu': vu ? 1 : 0,
      'note': note,
      'date_visionnage': dateVisionnage?.toIso8601String(),
      'image_path': imagePath,
      'tmdb_id': tmdbId,
      'date_ajout': dateAjout.toIso8601String(),
    };
  }

  factory Titre.fromMap(Map<String, Object?> map) {
    final rawGenres = map['genres'];
    List<String> parsedGenres = const [];
    if (rawGenres is String && rawGenres.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawGenres);
        if (decoded is List) {
          parsedGenres = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {
        parsedGenres = rawGenres
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
    } else if (rawGenres is List) {
      parsedGenres = rawGenres.map((e) => e.toString()).toList();
    }

    return Titre(
      id: map['id'] as int?,
      userId: map['user_id'] as int? ?? 0,
      nom: map['nom'] as String? ?? '',
      type: TitreType.fromDb(map['type'] as String?),
      genres: parsedGenres,
      annee: map['annee'] as int? ?? 0,
      duree: map['duree'] as int? ?? 0,
      plateforme: map['plateforme'] as String? ?? 'Autre',
      realisateur: map['realisateur'] as String? ?? '',
      acteurs: map['acteurs'] as String? ?? '',
      synopsis: map['synopsis'] as String? ?? '',
      saison: map['saison'] as int?,
      episode: map['episode'] as int?,
      vu: (map['vu'] as int? ?? 0) == 1,
      note: (map['note'] as num?)?.toDouble(),
      dateVisionnage: DateTime.tryParse(
        map['date_visionnage'] as String? ?? '',
      ),
      imagePath: map['image_path'] as String?,
      tmdbId: map['tmdb_id'] as int?,
      dateAjout:
          DateTime.tryParse(map['date_ajout'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  /// Snapshot complet utilisé par les listes partagées.
  Map<String, Object?> toJson() => {
    'nom': nom,
    'type': type.name,
    'genres': genres,
    'annee': annee,
    'duree': duree,
    'plateforme': plateforme,
    'realisateur': realisateur,
    'acteurs': acteurs,
    'synopsis': synopsis,
    'saison': saison,
    'episode': episode,
    'vu': vu,
    'note': note,
    'date_visionnage': dateVisionnage?.toIso8601String(),
    'image_path': imagePath,
    'tmdb_id': tmdbId,
    'date_ajout': dateAjout.toIso8601String(),
  };

  factory Titre.fromJson(Map<String, Object?> json) {
    return Titre(
      userId: 0,
      nom: json['nom'] as String? ?? '',
      type: TitreType.fromDb(json['type'] as String?),
      genres:
          (json['genres'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      annee: (json['annee'] as num?)?.toInt() ?? 0,
      duree: (json['duree'] as num?)?.toInt() ?? 0,
      plateforme: json['plateforme'] as String? ?? 'Autre',
      realisateur: json['realisateur'] as String? ?? '',
      acteurs: json['acteurs'] as String? ?? '',
      synopsis: json['synopsis'] as String? ?? '',
      saison: (json['saison'] as num?)?.toInt(),
      episode: (json['episode'] as num?)?.toInt(),
      vu: json['vu'] == true,
      note: (json['note'] as num?)?.toDouble(),
      dateVisionnage: DateTime.tryParse(
        json['date_visionnage'] as String? ?? '',
      ),
      imagePath: json['image_path'] as String?,
      tmdbId: (json['tmdb_id'] as num?)?.toInt(),
      dateAjout:
          DateTime.tryParse(json['date_ajout'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static const _unset = Object();
}
