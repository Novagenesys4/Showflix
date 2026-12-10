abstract final class ApiConfig {
  /// Clé TMDB fournie au build :
  /// flutter run --dart-define-from-file=keys.json
  /// (ou --dart-define=TMDB_API_KEY=votre_cle).
  static const tmdbApiKey = String.fromEnvironment('TMDB_API_KEY');

  /// Jeton de lecture TMDB (alternative à la clé v3).
  static const tmdbReadToken = String.fromEnvironment('TMDB_READ_TOKEN');

  /// Clé saisie depuis les réglages de l'application.
  static const tmdbKeyPreference = 'tmdb_api_key';

  static const tmdbImageBase = 'https://image.tmdb.org/t/p/w500';
}
