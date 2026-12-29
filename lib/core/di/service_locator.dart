import 'package:get_it/get_it.dart';

import '../../features/movies/data/datasources/movie_remote_data_source.dart';
import '../../features/movies/data/repositories/movie_repository_impl.dart';
import '../../features/movies/domain/repositories/movie_repository.dart';
import '../../features/movies/domain/usecases/get_now_playing_movies.dart';
import '../../features/movies/presentation/cubit/movies_cubit.dart';
import '../network/dio_client.dart';

final GetIt sl = GetIt.instance;

/// Registers all core and feature dependencies in the GetIt container.
void setupServiceLocator() {
  if (sl.isRegistered<DioClient>()) return;

  // Core
  sl.registerLazySingleton<DioClient>(DioClient.new);

  // Data sources
  sl.registerLazySingleton<MovieRemoteDataSource>(
    () => MovieRemoteDataSourceImpl(dioClient: sl<DioClient>()),
  );

  // Repositories
  sl.registerLazySingleton<MovieRepository>(
    () => MovieRepositoryImpl(sl<MovieRemoteDataSource>()),
  );

  // Use cases
  sl.registerLazySingleton<GetNowPlayingMovies>(
    () => GetNowPlayingMovies(sl<MovieRepository>()),
  );

  // Cubits
  sl.registerFactory<MoviesCubit>(
    () => MoviesCubit(getNowPlayingMovies: sl<GetNowPlayingMovies>()),
  );
}
