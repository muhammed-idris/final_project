import 'package:material_ui/material_ui.dart';

import '../../features/movies/domain/entities/movie.dart';
import '../../features/movies/presentation/screens/home_screen.dart';
import '../../features/movies/presentation/screens/movie_details_screen.dart';

/// Arguments passed cleanly from Screen 1 to Screen 3 without extra API calls.
class MovieDetailsArgs {
  const MovieDetailsArgs({
    required this.movie,
    required this.heroTag,
  });

  final Movie movie;
  final String heroTag;
}

/// Centralized application routes strictly limited to Screen 1 and Screen 3.
abstract final class AppRouter {
  static const String home = '/';
  static const String movieDetails = '/movie-details';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const HomeScreen(),
        );

      case movieDetails:
        final args = settings.arguments;
        if (args is MovieDetailsArgs) {
          return PageRouteBuilder<void>(
            settings: settings,
            transitionDuration: const Duration(milliseconds: 300),
            reverseTransitionDuration: const Duration(milliseconds: 240),
            pageBuilder: (_, _, _) => MovieDetailsScreen(
              movie: args.movie,
              heroTag: args.heroTag,
            ),
            transitionsBuilder: (_, animation, _, child) {
              final curved = CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              );
              return FadeTransition(
                opacity: curved,
                child: child,
              );
            },
          );
        }
        return MaterialPageRoute<void>(
          settings: const RouteSettings(name: home),
          builder: (_) => const HomeScreen(),
        );

      default:
        return MaterialPageRoute<void>(
          settings: const RouteSettings(name: home),
          builder: (_) => const HomeScreen(),
        );
    }
  }
}
