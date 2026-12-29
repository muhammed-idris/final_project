/// Pure Dart lookup tables for TMDB movie genre IDs and ISO 639-1 languages.
abstract final class TmdbGenreMap {
  static const Map<int, String> _genres = {
    28: 'Action',
    12: 'Adventure',
    16: 'Animation',
    35: 'Comedy',
    80: 'Crime',
    99: 'Documentary',
    18: 'Drama',
    10751: 'Family',
    14: 'Fantasy',
    36: 'History',
    27: 'Horror',
    10402: 'Music',
    9648: 'Mystery',
    10749: 'Romance',
    878: 'Sci-Fi',
    10770: 'TV Movie',
    53: 'Thriller',
    10752: 'War',
    37: 'Western',
  };

  static const Map<String, String> _languages = {
    'en': 'English',
    'ar': 'Arabic',
    'fr': 'French',
    'es': 'Spanish',
    'de': 'German',
    'it': 'Italian',
    'ja': 'Japanese',
    'ko': 'Korean',
    'zh': 'Chinese',
    'hi': 'Hindi',
    'pt': 'Portuguese',
    'ru': 'Russian',
    'tr': 'Turkish',
    'nl': 'Dutch',
    'sv': 'Swedish',
    'pl': 'Polish',
    'th': 'Thai',
    'id': 'Indonesian',
  };

  /// Maps TMDB [genreIds] to display names, omitting unknown IDs.
  static List<String> resolveGenres(List<int> genreIds) {
    final names = <String>[];
    for (final id in genreIds) {
      final name = _genres[id];
      if (name != null) {
        names.add(name);
      }
    }
    return names;
  }

  /// Formats genre names like `"Drama, Horror, Mystery & Thriller"`.
  static String formatGenreLine(List<int> genreIds, {int maxCount = 4}) {
    final names = resolveGenres(genreIds).take(maxCount).toList(growable: false);
    if (names.isEmpty) return 'Movie';
    if (names.length == 1) return names.first;
    if (names.length == 2) return '${names[0]} & ${names[1]}';
    final leading = names.sublist(0, names.length - 1).join(', ');
    return '$leading & ${names.last}';
  }

  /// Resolves an ISO 639-1 [code] (e.g. `en`) to a readable language name.
  static String resolveLanguage(String code) {
    final normalized = code.trim().toLowerCase();
    if (normalized.isEmpty) return 'Unknown';
    return _languages[normalized] ?? normalized.toUpperCase();
  }
}
