import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/request_canceller.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/movie.dart';
import '../../domain/repositories/movie_repository.dart';
import '../datasources/movie_remote_data_source.dart';

/// Repository boundary mapping DTOs and data exceptions into pure domain
/// [Movie] entities and explicit [Failure] values.
class MovieRepositoryImpl implements MovieRepository {
  const MovieRepositoryImpl(this._remoteDataSource);

  final MovieRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<Movie>>> getNowPlayingMovies({
    int page = 1,
    RequestCanceller? canceller,
  }) async {
    try {
      final models = await _remoteDataSource.getNowPlayingMovies(
        page: page,
        canceller: canceller,
      );
      final entities = models
          .map((model) => model.toEntity())
          .toList(growable: false);
      return Success<List<Movie>>(entities);
    } on MissingApiKeyException catch (e) {
      return ErrorResult<List<Movie>>(AuthFailure(e.message));
    } on NetworkException catch (e) {
      return ErrorResult<List<Movie>>(NetworkFailure(e.message));
    } on TimeoutException catch (e) {
      return ErrorResult<List<Movie>>(TimeoutFailure(e.message));
    } on RequestCancelledException catch (e) {
      return ErrorResult<List<Movie>>(CancelledFailure(e.message));
    } on ParsingException catch (e) {
      return ErrorResult<List<Movie>>(ParsingFailure(e.message));
    } on ServerException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        return ErrorResult<List<Movie>>(AuthFailure(e.message));
      }
      return ErrorResult<List<Movie>>(
        ServerFailure(e.message, statusCode: e.statusCode),
      );
    } catch (_) {
      return const ErrorResult<List<Movie>>(UnexpectedFailure());
    }
  }
}
