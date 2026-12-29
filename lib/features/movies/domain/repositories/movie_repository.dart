import '../../../../core/utils/request_canceller.dart';
import '../../../../core/utils/result.dart';
import '../entities/movie.dart';

/// Pure domain contract for fetching TMDB movie data.
abstract interface class MovieRepository {
  Future<Result<List<Movie>>> getNowPlayingMovies({
    int page = 1,
    RequestCanceller? canceller,
  });
}
