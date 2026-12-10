import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_config.dart';
import '../core/text_utils.dart';
import '../data/models/titre.dart';

class TmdbException implements Exception {
  const TmdbException(this.message, {this.missingKey = false});
  final String message;
  final bool missingKey;

  @override
  String toString() => message;
}

class TmdbSearchResult {
  const TmdbSearchResult({
    required this.id,
    required this.type,
    required this.title,
    required this.year,
    required this.posterUrl,
    required this.overview,
    required this.voteAverage,
  });

  final int id;
  final TitreType type;
  final String title;
  final int? year;
  final String? posterUrl;
  final String overview;
  final double voteAverage;

  String get subtitle {
    final parts = <String>[
      type.label,
      if (year != null) year.toString(),
      if (voteAverage > 0) '★ ${voteAverage.toStringAsFixed(1)}',
    ];
    return parts.join(' · ');
  }
}

class TmdbTitleDetails {
  const TmdbTitleDetails({
    required this.searchResult,
    required this.synopsis,
    required this.genres,
    required this.duration,
    required this.director,
    required this.actors,
    required this.platform,
    required this.posterUrl,
    this.saison,
    this.episode,
  });

  final TmdbSearchResult searchResult;
  final String synopsis;
  final List<String> genres;
  final int duration;
  final String director;
  final String actors;
  final String platform;
  final String? posterUrl;
  final int? saison;
  final int? episode;
}

class TmdbService {
  TmdbService(
    this._preferences, {
    String? compiledApiKey,
    String? compiledReadToken,
    this.client,
  }) : _compiledApiKey = (compiledApiKey ?? ApiConfig.tmdbApiKey).trim(),
       _compiledReadToken = (compiledReadToken ?? ApiConfig.tmdbReadToken)
           .trim();

  final SharedPreferences _preferences;
  final String _compiledApiKey;
  final String _compiledReadToken;

  /// Client HTTP injectable (tests) ; `null` utilise `http.get`.
  final http.Client? client;

  String get _manualKey =>
      _preferences.getString(ApiConfig.tmdbKeyPreference)?.trim() ?? '';

  /// Une clé transmise à la compilation est prioritaire sur la clé saisie
  /// dans les réglages, quel que soit l'ordre de saisie.
  bool get hasCompiledCredentials =>
      _compiledApiKey.isNotEmpty || _compiledReadToken.isNotEmpty;

  String get _apiKey => hasCompiledCredentials ? _compiledApiKey : _manualKey;

  bool get hasCredentials =>
      _apiKey.isNotEmpty || _compiledReadToken.isNotEmpty;

  bool get isUsingManualKey => !hasCompiledCredentials && _manualKey.isNotEmpty;

  bool get isUsingCompiledKey => hasCompiledCredentials;

  Future<void> saveManualKey(String key) async {
    final cleaned = key.trim();
    if (cleaned.isEmpty) {
      await _preferences.remove(ApiConfig.tmdbKeyPreference);
    } else {
      await _preferences.setString(ApiConfig.tmdbKeyPreference, cleaned);
    }
  }

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    if (_compiledReadToken.isNotEmpty)
      'Authorization': 'Bearer $_compiledReadToken',
  };

  Map<String, String> _queryParameters(Map<String, String> extra) => {
    'language': 'fr-FR',
    if (_compiledReadToken.isEmpty) 'api_key': _apiKey,
    ...extra,
  };

  Future<List<TmdbSearchResult>> search(String query) async {
    final cleaned = query.trim();
    if (cleaned.isEmpty) return const [];
    if (!hasCredentials) {
      throw const TmdbException(
        'Ajoutez votre clé API TMDB dans les réglages pour utiliser la '
        'recherche automatique.',
        missingKey: true,
      );
    }

    final uri = Uri.https(
      'api.themoviedb.org',
      '/3/search/multi',
      _queryParameters({
        'query': cleaned,
        'include_adult': 'false',
        'page': '1',
      }),
    );

    final payload = await _getJson(uri);
    final results = payload['results'];
    if (results is! List) return const [];

    return results
        .whereType<Map<String, dynamic>>()
        .where((item) {
          final type = item['media_type'];
          return type == 'movie' || type == 'tv';
        })
        .map((item) {
          final type = TitreType.fromTmdb(item['media_type'] as String?);
          final title = (item['title'] ?? item['name'] ?? '').toString();
          final date = (item['release_date'] ?? item['first_air_date'] ?? '')
              .toString();
          final posterPath = item['poster_path'] as String?;
          return TmdbSearchResult(
            id: (item['id'] as num).toInt(),
            type: type,
            title: title,
            year: date.length >= 4 ? int.tryParse(date.substring(0, 4)) : null,
            posterUrl: posterPath == null
                ? null
                : '${ApiConfig.tmdbImageBase}$posterPath',
            overview: (item['overview'] ?? '').toString(),
            voteAverage: (item['vote_average'] as num?)?.toDouble() ?? 0,
          );
        })
        .where((item) => item.title.trim().isNotEmpty)
        .toList();
  }

  Future<TmdbTitleDetails> details(TmdbSearchResult result) async {
    final uri = Uri.https(
      'api.themoviedb.org',
      '/3/${result.type.tmdbValue}/${result.id}',
      _queryParameters({'append_to_response': 'credits'}),
    );
    final payload = await _getJson(uri);

    final rawGenres = payload['genres'];
    final genres = <String>[];
    if (rawGenres is List) {
      for (final genre in rawGenres) {
        if (genre is Map && genre['name'] != null) {
          final mapped = _mapGenre(genre['name'].toString());
          if (!genres.contains(mapped)) genres.add(mapped);
        }
      }
    }

    var duration = 0;
    if (result.type == TitreType.film) {
      duration = (payload['runtime'] as num?)?.toInt() ?? 0;
    } else {
      final runtimes = payload['episode_run_time'];
      if (runtimes is List && runtimes.isNotEmpty) {
        duration = (runtimes.first as num?)?.toInt() ?? 0;
      }
      duration = duration > 0 ? duration : 45;
    }

    final credits = payload['credits'];
    var director = '';
    final actors = <String>[];

    final createdBy = payload['created_by'];
    if (result.type == TitreType.serie && createdBy is List) {
      director = createdBy
          .whereType<Map>()
          .map((item) => item['name']?.toString() ?? '')
          .where((name) => name.isNotEmpty)
          .take(3)
          .join(', ');
    }

    if (credits is Map) {
      final crew = credits['crew'];
      if (director.isEmpty && crew is List) {
        director = crew
            .whereType<Map>()
            .where((member) => member['job'] == 'Director')
            .map((member) => member['name']?.toString() ?? '')
            .where((name) => name.isNotEmpty)
            .take(2)
            .join(', ');
      }
      final cast = credits['cast'];
      if (cast is List) {
        actors.addAll(
          cast
              .whereType<Map>()
              .map((member) => member['name']?.toString() ?? '')
              .where((name) => name.isNotEmpty)
              .take(6),
        );
      }
    }

    final platform = await _fetchPlatform(result);

    return TmdbTitleDetails(
      searchResult: result,
      synopsis: (payload['overview'] ?? '').toString().trim(),
      genres: genres,
      duration: duration > 0
          ? duration
          : (result.type == TitreType.serie ? 45 : 120),
      director: director,
      actors: actors.join(', '),
      platform: platform,
      posterUrl: result.posterUrl,
      saison: result.type == TitreType.serie ? 1 : null,
      episode: result.type == TitreType.serie ? 1 : null,
    );
  }

  Future<String> _fetchPlatform(TmdbSearchResult result) async {
    try {
      final uri = Uri.https(
        'api.themoviedb.org',
        '/3/${result.type.tmdbValue}/${result.id}/watch/providers',
        _queryParameters(const {}),
      );
      final payload = await _getJson(uri);
      final results = payload['results'];
      if (results is Map) {
        final providers =
            _providerNames(results['FR']) ??
            _providerNames(results['US']) ??
            _providerNames(
              results.values.firstWhere(
                (value) => value is Map,
                orElse: () => null,
              ),
            );
        if (providers != null && providers.isNotEmpty) {
          return _mapPlatform(providers.first);
        }
      }
    } catch (_) {
      // Les fournisseurs ne sont pas indispensables au pré-remplissage.
    }
    return 'Autre';
  }

  List<String>? _providerNames(Object? region) {
    if (region is! Map) return null;
    for (final key in ['flatrate', 'free', 'ads']) {
      final list = region[key];
      if (list is List && list.isNotEmpty) {
        final names = list
            .whereType<Map>()
            .map((item) => item['provider_name']?.toString() ?? '')
            .where((name) => name.isNotEmpty)
            .toList();
        if (names.isNotEmpty) return names;
      }
    }
    return null;
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    try {
      final request =
          client?.get(uri, headers: _headers) ??
          http.get(uri, headers: _headers);
      final response = await request.timeout(const Duration(seconds: 20));
      if (response.statusCode == 401) {
        throw const TmdbException(
          'Clé TMDB invalide. Vérifiez-la dans les réglages.',
        );
      }
      if (response.statusCode == 429) {
        throw const TmdbException(
          'Trop de requêtes TMDB. Réessayez dans quelques secondes.',
        );
      }
      if (response.statusCode != 200) {
        throw TmdbException(
          'TMDB est indisponible (erreur ${response.statusCode}).',
        );
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) return decoded;
      return <String, dynamic>{};
    } on TmdbException {
      rethrow;
    } catch (_) {
      throw const TmdbException(
        'Connexion impossible. Vérifiez votre réseau et réessayez.',
      );
    }
  }

  String _mapGenre(String raw) {
    final normalized = normalizeText(raw);
    if (normalized.contains('science') || normalized.contains('sci-fi')) {
      return 'Science-Fiction';
    }
    if (normalized.contains('animation')) return 'Animation';
    if (normalized.contains('comed')) return 'Comédie';
    if (normalized.contains('crime')) return 'Crime';
    if (normalized.contains('document')) return 'Documentaire';
    if (normalized.contains('drame') || normalized.contains('drama')) {
      return 'Drame';
    }
    if (normalized.contains('famille') || normalized.contains('family')) {
      return 'Famille';
    }
    if (normalized.contains('fantast')) return 'Fantastique';
    if (normalized.contains('guerre') || normalized.contains('war')) {
      return 'Guerre';
    }
    if (normalized.contains('histoire') || normalized.contains('history')) {
      return 'Histoire';
    }
    if (normalized.contains('horreur') || normalized.contains('horror')) {
      return 'Horreur';
    }
    if (normalized.contains('musique') || normalized.contains('music')) {
      return 'Musique';
    }
    if (normalized.contains('myst')) return 'Mystère';
    if (normalized.contains('romance')) return 'Romance';
    if (normalized.contains('thriller') || normalized.contains('suspense')) {
      return 'Thriller';
    }
    if (normalized.contains('western')) return 'Western';
    if (normalized.contains('action') || normalized.contains('aventure')) {
      return normalized.contains('aventure') ? 'Aventure' : 'Action';
    }
    return raw;
  }

  String _mapPlatform(String raw) {
    final normalized = normalizeText(raw);
    for (final platform in kPlatforms) {
      final candidate = normalizeText(platform);
      if (normalized.contains(candidate) || candidate.contains(normalized)) {
        return platform;
      }
    }
    if (normalized.contains('amazon') || normalized.contains('prime')) {
      return 'Prime Video';
    }
    if (normalized.contains('disney')) return 'Disney+';
    if (normalized.contains('apple')) return 'Apple TV+';
    if (normalized.contains('canal')) return 'Canal+';
    if (normalized.contains('paramount')) return 'Paramount+';
    return 'Autre';
  }
}
