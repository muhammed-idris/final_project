import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/movie.dart';

enum MoviesStatus {
  initial,
  loading,
  loaded,
  empty,
  error,
}

enum MovieSortOption {
  nowPlaying('Now Playing'),
  topRated('Top Rated'),
  newest('Newest First'),
  popularity('Most Popular');

  const MovieSortOption(this.label);

  final String label;
}

class MoviesState extends Equatable {
  const MoviesState({
    this.status = MoviesStatus.initial,
    this.movies = const [],
    this.searchQuery = '',
    this.sortOption = MovieSortOption.nowPlaying,
    this.favoriteMovieIds = const <int>{},
    this.failure,
  });

  final MoviesStatus status;
  final List<Movie> movies;
  final String searchQuery;
  final MovieSortOption sortOption;
  final Set<int> favoriteMovieIds;
  final Failure? failure;

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      sortOption != MovieSortOption.nowPlaying;

  bool isFavorite(int movieId) => favoriteMovieIds.contains(movieId);

  /// Movies matching the active search query and sort order.
  List<Movie> get visibleMovies {
    final query = searchQuery.trim().toLowerCase();
    final filtered = query.isEmpty
        ? List<Movie>.of(movies)
        : movies.where((movie) {
            final inTitle = movie.title.toLowerCase().contains(query);
            final inOriginal =
                movie.originalTitle.toLowerCase().contains(query);
            final inGenres = movie.genres
                .any((genre) => genre.toLowerCase().contains(query));
            return inTitle || inOriginal || inGenres;
          }).toList();

    switch (sortOption) {
      case MovieSortOption.nowPlaying:
        break;
      case MovieSortOption.topRated:
        filtered.sort((a, b) => b.voteAverage.compareTo(a.voteAverage));
      case MovieSortOption.newest:
        filtered.sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
      case MovieSortOption.popularity:
        filtered.sort((a, b) => b.popularity.compareTo(a.popularity));
    }
    return filtered;
  }

  /// Featured carousel items (top 5 from the visible catalog).
  List<Movie> get featuredMovies =>
      visibleMovies.take(5).toList(growable: false);

  /// "My List" row: prioritizes user-favorited movies first, then now-playing
  /// titles so the shelf stays populated and reflects live favorite toggles.
  List<Movie> get myListMovies {
    final source = visibleMovies;
    if (source.isEmpty) return const [];
    if (favoriteMovieIds.isEmpty) {
      return source;
    }
    final favorites = <Movie>[];
    final others = <Movie>[];
    for (final movie in source) {
      if (favoriteMovieIds.contains(movie.id)) {
        favorites.add(movie);
      } else {
        others.add(movie);
      }
    }
    return [...favorites, ...others];
  }

  /// "Recommended" row: highest-rated movies from the current catalog.
  List<Movie> get recommendedMovies {
    final source = List<Movie>.of(visibleMovies);
    if (source.isEmpty) return const [];
    source.sort((a, b) {
      final ratingCompare = b.voteAverage.compareTo(a.voteAverage);
      if (ratingCompare != 0) return ratingCompare;
      return b.popularity.compareTo(a.popularity);
    });
    return source;
  }

  MoviesState copyWith({
    MoviesStatus? status,
    List<Movie>? movies,
    String? searchQuery,
    MovieSortOption? sortOption,
    Set<int>? favoriteMovieIds,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return MoviesState(
      status: status ?? this.status,
      movies: movies ?? this.movies,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOption: sortOption ?? this.sortOption,
      favoriteMovieIds: favoriteMovieIds ?? this.favoriteMovieIds,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [
        status,
        movies,
        searchQuery,
        sortOption,
        favoriteMovieIds,
        failure,
      ];
}
