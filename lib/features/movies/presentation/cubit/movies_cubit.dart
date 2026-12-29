import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/request_canceller.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/movie.dart';
import '../../domain/usecases/get_now_playing_movies.dart';
import 'movies_state.dart';

class MoviesCubit extends Cubit<MoviesState> {
  MoviesCubit({
    required this._getNowPlayingMovies,
  }) : super(const MoviesState());

  final GetNowPlayingMovies _getNowPlayingMovies;
  RequestCanceller? _activeCanceller;

  /// Loads the TMDB "Now Playing" movie list, cancelling any in-flight call.
  Future<void> loadNowPlayingMovies() async {
    _activeCanceller?.cancel('Superseded by a new now playing request');
    final canceller = RequestCanceller();
    _activeCanceller = canceller;

    emit(
      state.copyWith(
        status: MoviesStatus.loading,
        clearFailure: true,
      ),
    );

    final result = await _getNowPlayingMovies(canceller: canceller);
    if (isClosed || canceller.isCancelled) return;

    switch (result) {
      case Success<List<Movie>>(:final data):
        if (data.isEmpty) {
          emit(
            state.copyWith(
              status: MoviesStatus.empty,
              movies: const [],
              clearFailure: true,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: MoviesStatus.loaded,
              movies: data,
              clearFailure: true,
            ),
          );
        }
      case ErrorResult<List<Movie>>(:final failure):
        if (failure is CancelledFailure) return;
        emit(
          state.copyWith(
            status: MoviesStatus.error,
            failure: failure,
          ),
        );
    }
  }

  void updateSearchQuery(String query) {
    if (query == state.searchQuery) return;
    emit(state.copyWith(searchQuery: query));
  }

  void updateSortOption(MovieSortOption option) {
    if (option == state.sortOption) return;
    emit(state.copyWith(sortOption: option));
  }

  void clearFilters() {
    if (!state.hasActiveFilters) return;
    emit(
      state.copyWith(
        searchQuery: '',
        sortOption: MovieSortOption.nowPlaying,
      ),
    );
  }

  void toggleFavorite(int movieId) {
    final updated = Set<int>.of(state.favoriteMovieIds);
    if (!updated.add(movieId)) {
      updated.remove(movieId);
    }
    emit(state.copyWith(favoriteMovieIds: updated));
  }

  @override
  Future<void> close() {
    _activeCanceller?.cancel('MoviesCubit closed');
    return super.close();
  }
}
