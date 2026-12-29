import '../../../../core/error/exceptions.dart';
import '../../domain/entities/movie.dart';

/// Data transfer object representing a single TMDB movie payload.
class MovieModel {
  const MovieModel({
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

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    if (rawId is! num) {
      throw const ParsingException('Movie item is missing a valid numeric id.');
    }

    final rawTitle = (json['title'] as String?)?.trim();
    final rawOriginalTitle = (json['original_title'] as String?)?.trim();
    final resolvedTitle = (rawTitle != null && rawTitle.isNotEmpty)
        ? rawTitle
        : (rawOriginalTitle != null && rawOriginalTitle.isNotEmpty)
            ? rawOriginalTitle
            : 'Untitled Movie';

    final rawGenreIds = json['genre_ids'];
    final parsedGenreIds = rawGenreIds is List
        ? rawGenreIds.whereType<num>().map((id) => id.toInt()).toList()
        : const <int>[];

    return MovieModel(
      id: rawId.toInt(),
      title: resolvedTitle,
      originalTitle: rawOriginalTitle ?? resolvedTitle,
      overview: (json['overview'] as String?)?.trim() ?? '',
      posterPath: _cleanNullablePath(json['poster_path']),
      backdropPath: _cleanNullablePath(json['backdrop_path']),
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
      popularity: (json['popularity'] as num?)?.toDouble() ?? 0.0,
      releaseDate: (json['release_date'] as String?)?.trim() ?? '',
      genreIds: parsedGenreIds,
      adult: json['adult'] == true,
      originalLanguage: (json['original_language'] as String?)?.trim() ?? '',
    );
  }

  Movie toEntity() {
    return Movie(
      id: id,
      title: title,
      originalTitle: originalTitle,
      overview: overview,
      posterPath: posterPath,
      backdropPath: backdropPath,
      voteAverage: voteAverage,
      voteCount: voteCount,
      popularity: popularity,
      releaseDate: releaseDate,
      genreIds: List<int>.unmodifiable(genreIds),
      adult: adult,
      originalLanguage: originalLanguage,
    );
  }

  static String? _cleanNullablePath(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
