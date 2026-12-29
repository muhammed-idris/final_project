import 'package:equatable/equatable.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/tmdb_genre_map.dart';
import '../../../../core/utils/date_formatter.dart';

/// Pure domain entity representing a movie returned by TMDB.
/// Contains zero Flutter, Dio, or JSON serialization dependencies.
class Movie extends Equatable {
  const Movie({
    required this.id,
    required this.title,
    required this.originalTitle,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.voteAverage,
    required this.voteCount,
    required this.popularity,
    required this.releaseDate,
    required this.genreIds,
    required this.adult,
    required this.originalLanguage,
  });

  final int id;
  final String title;
  final String originalTitle;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final double voteAverage;
  final int voteCount;
  final double popularity;
  final String releaseDate;
  final List<int> genreIds;
  final bool adult;
  final String originalLanguage;

  /// Full TMDB poster URL (`w185`) or `null` when unavailable.
  String? get posterUrl => ApiConstants.buildImageUrl(posterPath);

  /// Full TMDB backdrop URL (`w185`) or `null` when unavailable.
  String? get backdropUrl => ApiConstants.buildImageUrl(backdropPath);

  /// Preferred landscape banner image with automatic fallback to poster.
  String? get preferredBannerUrl => backdropUrl ?? posterUrl;

  /// Preferred portrait poster image with automatic fallback to backdrop.
  String? get preferredPosterUrl => posterUrl ?? backdropUrl;

  /// Converts TMDB's 0–10 rating into the 0–5 star scale shown in the design.
  double get starRating => (voteAverage / 2.0).clamp(0.0, 5.0);

  String get formattedStarRating => starRating.toStringAsFixed(1);

  String get formattedTmdbScore => voteAverage.toStringAsFixed(1);

  List<String> get genres => TmdbGenreMap.resolveGenres(genreIds);

  String get primaryGenre => genres.isNotEmpty ? genres.first : 'Movie';

  String get formattedGenres => TmdbGenreMap.formatGenreLine(genreIds);

  String get languageName => TmdbGenreMap.resolveLanguage(originalLanguage);

  String get languageCode =>
      originalLanguage.trim().isEmpty ? 'N/A' : originalLanguage.toUpperCase();

  String get ageRatingLabel => adult ? '+18' : 'PG-13';

  String get formattedFullDate => DateFormatter.formatFullDate(releaseDate);

  String get formattedShortDate => DateFormatter.formatShortDate(releaseDate);

  String get releaseYear => DateFormatter.extractYear(releaseDate);

  String get formattedVoteCount => DateFormatter.formatCompactCount(voteCount);

  String get formattedPopularity => popularity.toStringAsFixed(0);

  String get tmdbWebUrl => ApiConstants.buildMovieWebUrl(id);

  @override
  List<Object?> get props => [
        id,
        title,
        originalTitle,
        overview,
        posterPath,
        backdropPath,
        voteAverage,
        voteCount,
        popularity,
        releaseDate,
        genreIds,
        adult,
        originalLanguage,
      ];
}
