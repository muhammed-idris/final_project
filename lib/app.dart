import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/service_locator.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/movies/presentation/cubit/movies_cubit.dart';

class MovieApp extends StatelessWidget {
  const MovieApp({
    super.key,
    this.moviesCubit,
  });

  /// Optional override for widget testing.
  final MoviesCubit? moviesCubit;

  @override
  Widget build(BuildContext context) {
    final Widget materialApp = MaterialApp(
      title: 'Now Playing Movies',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: AppRouter.home,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );

    if (moviesCubit != null) {
      return BlocProvider<MoviesCubit>.value(
        value: moviesCubit!,
        child: materialApp,
      );
    }

    return BlocProvider<MoviesCubit>(
      create: (_) => sl<MoviesCubit>()..loadNowPlayingMovies(),
      child: materialApp,
    );
  }
}
