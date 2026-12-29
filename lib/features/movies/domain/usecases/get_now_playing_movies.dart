import '../../../../core/utils/request_canceller.dart';
import '../../../../core/utils/result.dart';
import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

/// Fetches the current "Now Playing" movie catalog from [MovieRepository].
class GetNowPlayingMovies {
  const GetNowPlayingMovies(this._repository);

  final MovieRepository _repository;

  Future<Result<List<Movie>>> call({
    int page = 1,
    RequestCanceller? canceller,
  }) {
    return _repository.getNowPlayingMovies(
      page: page,
      canceller: canceller,
    );
  }
}
