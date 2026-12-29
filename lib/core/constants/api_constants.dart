/// Centralized TMDB API configuration.
///
/// Provide your TMDB API key at build/run time via:
/// `flutter run --dart-define=TMDB_API_KEY=your_api_key_here`
abstract final class ApiConstants {
  static const String baseUrl = 'https://api.themoviedb.org/3';
  static const String nowPlayingEndpoint = '/movie/now_playing';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w185/';
  static const String tmdbWebMovieBaseUrl = 'https://www.themoviedb.org/movie/';

  static const String tmdbApiKey = String.fromEnvironment(
    'TMDB_API_KEY',
    defaultValue: '7027dcd8f451f08626fa6ee49e511b9e',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  /// Builds a valid TMDB image URL from a relative [path] (e.g. `/abc.jpg`).
  /// Returns `null` when [path] is null or blank.
  static String? buildImageUrl(String? path) {
    if (path == null) return null;
    final trimmed = path.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final normalized = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    return '$imageBaseUrl$normalized';
  }

  /// Builds the public TMDB movie page URL for [movieId].
  static String buildMovieWebUrl(int movieId) => '$tmdbWebMovieBaseUrl$movieId';
}
