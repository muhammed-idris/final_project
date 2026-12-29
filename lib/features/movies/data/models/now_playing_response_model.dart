import '../../../../core/error/exceptions.dart';
import 'movie_model.dart';

/// DTO representing TMDB's `/movie/now_playing` paginated envelope.
class NowPlayingResponseModel {
  const NowPlayingResponseModel({
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  final int page;
  final List<MovieModel> results;
  final int totalPages;
  final int totalResults;

  factory NowPlayingResponseModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    if (rawResults is! List) {
      throw const ParsingException(
        'Expected a "results" array in the TMDB now playing response.',
      );
    }

    final movies = <MovieModel>[];
    for (final item in rawResults) {
      if (item is Map<String, dynamic>) {
        movies.add(MovieModel.fromJson(item));
      } else if (item is Map) {
        movies.add(MovieModel.fromJson(Map<String, dynamic>.from(item)));
      }
    }

    return NowPlayingResponseModel(
      page: (json['page'] as num?)?.toInt() ?? 1,
      results: movies,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 1,
      totalResults: (json['total_results'] as num?)?.toInt() ?? movies.length,
    );
  }
}
