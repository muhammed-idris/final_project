import 'package:final_project/app.dart';
import 'package:final_project/core/constants/api_constants.dart';
import 'package:final_project/core/error/exceptions.dart';
import 'package:final_project/core/error/failures.dart';
import 'package:final_project/core/utils/date_formatter.dart';
import 'package:final_project/core/utils/request_canceller.dart';
import 'package:final_project/core/utils/result.dart';
import 'package:final_project/features/movies/data/datasources/movie_remote_data_source.dart';
import 'package:final_project/features/movies/data/models/movie_model.dart';
import 'package:final_project/features/movies/data/repositories/movie_repository_impl.dart';
import 'package:final_project/features/movies/domain/entities/movie.dart';
import 'package:final_project/features/movies/domain/repositories/movie_repository.dart';
import 'package:final_project/features/movies/domain/usecases/get_now_playing_movies.dart';
import 'package:final_project/features/movies/presentation/cubit/movies_cubit.dart';
import 'package:final_project/features/movies/presentation/cubit/movies_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeRemoteDataSource implements MovieRemoteDataSource {
  _FakeRemoteDataSource({this.models = const [], this.error});

  final List<MovieModel> models;
  final Object? error;

  @override
  Future<List<MovieModel>> getNowPlayingMovies({
    int page = 1,
    RequestCanceller? canceller,
  }) async {
    if (error != null) throw error!;
    return models;
  }
}

class _FakeMovieRepository implements MovieRepository {
  _FakeMovieRepository(this.handler);

  final Future<Result<List<Movie>>> Function() handler;
  int callCount = 0;

  @override
  Future<Result<List<Movie>>> getNowPlayingMovies({
    int page = 1,
    RequestCanceller? canceller,
  }) {
    callCount++;
    return handler();
  }
}

Movie _sampleMovie({
  int id = 1,
  String title = 'Under Paris',
  double voteAverage = 9.4,
  String overview =
      'To save Paris from a bloodbath, a grieving scientist is forced to face her tragic past when a giant shark appears in the Seine and threatens an international triathlon across the city.',
  String? posterPath,
  String? backdropPath,
  bool adult = true,
  List<int> genreIds = const [28, 53, 27],
}) {
  return Movie(
    id: id,
    title: title,
    originalTitle: title,
    overview: overview,
    posterPath: posterPath,
    backdropPath: backdropPath,
    voteAverage: voteAverage,
    voteCount: 1520,
    popularity: 842.5,
    releaseDate: '2024-06-05',
    genreIds: genreIds,
    adult: adult,
    originalLanguage: 'fr',
  );
}

void main() {
  group('Core utilities & Data layer mapping', () {
    test('ApiConstants.buildImageUrl normalizes paths and handles null/empty',
        () {
      expect(ApiConstants.buildImageUrl(null), isNull);
      expect(ApiConstants.buildImageUrl('   '), isNull);
      expect(
        ApiConstants.buildImageUrl('/abc123.jpg'),
        'https://image.tmdb.org/t/p/w185/abc123.jpg',
      );
      expect(
        ApiConstants.buildImageUrl('abc123.jpg'),
        'https://image.tmdb.org/t/p/w185/abc123.jpg',
      );
    });

    test('DateFormatter formats ISO date to Figma banner format', () {
      expect(DateFormatter.formatFullDate('2020-03-15'), '15, March, 2020');
      expect(DateFormatter.formatShortDate('2024-06-05'), '05 Jun 2024');
      expect(DateFormatter.formatFullDate(''), 'TBA');
    });

    test('MovieRepositoryImpl maps DTOs to pure domain entities', () async {
      final repo = MovieRepositoryImpl(
        _FakeRemoteDataSource(
          models: [
            MovieModel.fromJson(const {
              'id': 42,
              'title': 'Rima',
              'original_title': 'Rima',
              'overview': 'A suspenseful thriller.',
              'poster_path': null,
              'backdrop_path': '/rima.jpg',
              'vote_average': 9.4,
              'vote_count': 410,
              'popularity': 120.0,
              'release_date': '2020-03-15',
              'genre_ids': [18, 27, 9648, 53],
              'adult': false,
              'original_language': 'ar',
            }),
          ],
        ),
      );

      final result = await repo.getNowPlayingMovies();
      expect(result, isA<Success<List<Movie>>>());
      final movie = (result as Success<List<Movie>>).data.first;
      expect(movie.title, 'Rima');
      expect(movie.posterUrl, isNull);
      expect(movie.backdropUrl, 'https://image.tmdb.org/t/p/w185/rima.jpg');
      expect(movie.formattedStarRating, '4.7');
      expect(movie.formattedGenres, 'Drama, Horror, Mystery & Thriller');
      expect(movie.languageName, 'Arabic');
      expect(movie.formattedFullDate, '15, March, 2020');
    });

    test('MovieRepositoryImpl maps exceptions into typed Failures', () async {
      final networkRepo = MovieRepositoryImpl(
        _FakeRemoteDataSource(error: const NetworkException()),
      );
      final netResult = await networkRepo.getNowPlayingMovies();
      expect(netResult, isA<ErrorResult<List<Movie>>>());
      expect((netResult as ErrorResult).failure, isA<NetworkFailure>());

      final keyRepo = MovieRepositoryImpl(
        _FakeRemoteDataSource(error: const MissingApiKeyException()),
      );
      final keyResult = await keyRepo.getNowPlayingMovies();
      expect((keyResult as ErrorResult).failure, isA<AuthFailure>());
    });
  });

  group('MoviesCubit & Screen 1 -> Screen 3 Widget Flows', () {
    testWidgets('renders Error state with Retry button and recovers on tap',
        (tester) async {
      tester.view.physicalSize = const Size(414, 896);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var attempt = 0;
      final repo = _FakeMovieRepository(() async {
        attempt++;
        if (attempt == 1) {
          return const ErrorResult<List<Movie>>(NetworkFailure());
        }
        return Success<List<Movie>>([
          _sampleMovie(id: 1, title: 'Under Paris'),
          _sampleMovie(id: 2, title: 'Damsel', voteAverage: 8.6, adult: false),
        ]);
      });

      final cubit = MoviesCubit(
        getNowPlayingMovies: GetNowPlayingMovies(repo),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(MovieApp(moviesCubit: cubit));
      await cubit.loadNowPlayingMovies();
      await tester.pumpAndSettle();

      expect(find.text('Unable to load movies'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('My List'), findsOneWidget);
      expect(find.text('Recommended'), findsOneWidget);
      expect(find.text('Under Paris'), findsWidgets);
    });

    testWidgets('renders Empty state cleanly when TMDB returns no movies',
        (tester) async {
      tester.view.physicalSize = const Size(414, 896);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = _FakeMovieRepository(
        () async => const Success<List<Movie>>([]),
      );
      final cubit = MoviesCubit(
        getNowPlayingMovies: GetNowPlayingMovies(repo),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(MovieApp(moviesCubit: cubit));
      await cubit.loadNowPlayingMovies();
      await tester.pumpAndSettle();

      expect(find.text('No movies now playing'), findsOneWidget);
      expect(find.text('Refresh'), findsOneWidget);
    });

    testWidgets(
        'renders Screen 1 cleanly on small phone, filters search, and navigates to Screen 3 without extra API requests',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final movies = [
        _sampleMovie(id: 101, title: 'Under Paris', voteAverage: 10.0),
        _sampleMovie(id: 102, title: 'Damsel', voteAverage: 8.8, adult: false),
      ];
      final repo = _FakeMovieRepository(
        () async => Success<List<Movie>>(movies),
      );
      final cubit = MoviesCubit(
        getNowPlayingMovies: GetNowPlayingMovies(repo),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(MovieApp(moviesCubit: cubit));
      await cubit.loadNowPlayingMovies();
      await tester.pumpAndSettle();

      expect(repo.callCount, 1);
      expect(find.text('My List'), findsOneWidget);

      // Search filters results in-memory cleanly
      await tester.enterText(find.byType(TextField), 'Paris');
      await tester.pumpAndSettle();
      expect(find.text('Under Paris'), findsWidgets);
      expect(find.text('Damsel'), findsNothing);

      // Tap movie card to navigate from Screen 1 -> Screen 3
      await tester.tap(find.text('Under Paris').first);
      await tester.pumpAndSettle();

      // Verify zero redundant API calls on Screen 3
      expect(repo.callCount, 1);
      expect(find.text('+18'), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);
      expect(find.text('5.0'), findsOneWidget);
      expect(find.text('Movie Info'), findsOneWidget);
      expect(find.text('Open TMDB'), findsOneWidget);

      // Toggle favorite on Screen 3 and verify Cubit state updates
      await tester.tap(find.byIcon(Icons.favorite_border_rounded));
      await tester.pumpAndSettle();
      expect(cubit.state.isFavorite(101), isTrue);
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
      expect(cubit.state.status, MoviesStatus.loaded);
    });

    testWidgets(
        'renders My List and Recommended modal bottom sheets without Infinity/NaN errors',
        (tester) async {
      tester.view.physicalSize = const Size(828, 1792);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final movies = [
        _sampleMovie(id: 1, title: 'Under Paris', voteAverage: 9.6),
        _sampleMovie(id: 2, title: 'Damsel', voteAverage: 8.8, adult: false),
        _sampleMovie(id: 3, title: 'Rima', voteAverage: 9.4, adult: false),
      ];
      final repo = _FakeMovieRepository(
        () async => Success<List<Movie>>(movies),
      );
      final cubit = MoviesCubit(
        getNowPlayingMovies: GetNowPlayingMovies(repo),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(MovieApp(moviesCubit: cubit));
      await cubit.loadNowPlayingMovies();
      await tester.pumpAndSettle();

      // Open "My List" modal bottom sheet
      await tester.tap(find.byTooltip('Browse all My List'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(GridView), findsOneWidget);
      expect(find.text('Under Paris'), findsWidgets);

      // Close "My List" sheet
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      // Open "Recommended" modal bottom sheet
      await tester.tap(find.byTooltip('Browse all Recommended'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(GridView), findsOneWidget);
      expect(find.text('Rima'), findsWidgets);
    });
  });
}
