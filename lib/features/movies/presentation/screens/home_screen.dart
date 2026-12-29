import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/size_config.dart';
import '../../domain/entities/movie.dart';
import '../cubit/movies_cubit.dart';
import '../cubit/movies_state.dart';
import '../widgets/featured_movie_carousel.dart';
import '../widgets/home_header.dart';
import '../widgets/home_search_bar.dart';
import '../widgets/home_shimmer_loading.dart';
import '../widgets/home_state_view.dart';
import '../widgets/movie_section_row.dart';
import '../widgets/sort_filter_bottom_sheet.dart';

/// Screen 1 (Home / Now Playing) implemented from the Figma Movie App template.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openMovieDetails(Movie movie, String heroTag) {
    Navigator.of(context).pushNamed(
      AppRouter.movieDetails,
      arguments: MovieDetailsArgs(
        movie: movie,
        heroTag: heroTag,
      ),
    );
  }

  void _openSortSheet() {
    final cubit = context.read<MoviesCubit>();
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SortFilterBottomSheet(
        selectedOption: cubit.state.sortOption,
        onSelected: cubit.updateSortOption,
        onRefresh: cubit.loadNowPlayingMovies,
      ),
    );
  }

  void _openSectionSheet({
    required String title,
    required String sectionKey,
    required List<Movie> movies,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SectionMoviesSheet(
        title: title,
        sectionKey: sectionKey,
        movies: movies,
        onMovieTap: _openMovieDetails,
      ),
    );
  }

  void _clearSearchAndFilters() {
    _searchController.clear();
    context.read<MoviesCubit>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final sizeConfig = SizeConfig.of(context);
    final cubit = context.read<MoviesCubit>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.ctaYellow,
          backgroundColor: AppColors.surface,
          onRefresh: cubit.loadNowPlayingMovies,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: HomeHeader(
                    sizeConfig: sizeConfig,
                    onMenuTap: _openSortSheet,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: sizeConfig.scaleH(AppSpacing.lg, min: 14, max: 24),
                    bottom: sizeConfig.scaleH(AppSpacing.xl, min: 18, max: 28),
                  ),
                  child: BlocBuilder<MoviesCubit, MoviesState>(
                    buildWhen: (previous, current) =>
                        previous.searchQuery != current.searchQuery ||
                        previous.sortOption != current.sortOption,
                    builder: (context, state) {
                      return HomeSearchBar(
                        controller: _searchController,
                        sizeConfig: sizeConfig,
                        hasActiveSort:
                            state.sortOption != MovieSortOption.nowPlaying,
                        hasQuery: state.searchQuery.isNotEmpty,
                        onChanged: cubit.updateSearchQuery,
                        onClear: () {
                          _searchController.clear();
                          cubit.updateSearchQuery('');
                        },
                        onFilterTap: _openSortSheet,
                      );
                    },
                  ),
                ),
              ),
              BlocBuilder<MoviesCubit, MoviesState>(
                buildWhen: (previous, current) =>
                    previous.status != current.status ||
                    previous.movies != current.movies ||
                    previous.searchQuery != current.searchQuery ||
                    previous.sortOption != current.sortOption ||
                    previous.favoriteMovieIds != current.favoriteMovieIds ||
                    previous.failure != current.failure,
                builder: (context, state) {
                  switch (state.status) {
                    case MoviesStatus.initial:
                    case MoviesStatus.loading:
                      return SliverToBoxAdapter(
                        child: HomeShimmerLoading(sizeConfig: sizeConfig),
                      );

                    case MoviesStatus.error:
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: HomeStateView.error(
                            message: state.failure?.message ??
                                'Something went wrong while fetching movies.',
                            onAction: cubit.loadNowPlayingMovies,
                          ),
                        ),
                      );

                    case MoviesStatus.empty:
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: HomeStateView.empty(
                            isFiltered: false,
                            onAction: cubit.loadNowPlayingMovies,
                          ),
                        ),
                      );

                    case MoviesStatus.loaded:
                      final visible = state.visibleMovies;
                      if (visible.isEmpty) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: HomeStateView.empty(
                              isFiltered: true,
                              onAction: _clearSearchAndFilters,
                            ),
                          ),
                        );
                      }

                      final featured = state.featuredMovies;
                      final myList = state.myListMovies;
                      final recommended = state.recommendedMovies;

                      return SliverList(
                        delegate: SliverChildListDelegate([
                          FeaturedMovieCarousel(
                            movies: featured,
                            sizeConfig: sizeConfig,
                            onMovieTap: _openMovieDetails,
                          ),
                          SizedBox(height: sizeConfig.sectionGap),
                          MovieSectionRow(
                            title: 'My List',
                            sectionKey: 'my_list',
                            movies: myList,
                            sizeConfig: sizeConfig,
                            onMovieTap: _openMovieDetails,
                            onSeeAllTap: () => _openSectionSheet(
                              title: 'My List',
                              sectionKey: 'my_list',
                              movies: myList,
                            ),
                          ),
                          SizedBox(
                            height: sizeConfig.scaleH(
                              AppSpacing.lg,
                              min: 14,
                              max: 24,
                            ),
                          ),
                          MovieSectionRow(
                            title: 'Recommended',
                            sectionKey: 'recommended',
                            movies: recommended,
                            sizeConfig: sizeConfig,
                            onMovieTap: _openMovieDetails,
                            onSeeAllTap: () => _openSectionSheet(
                              title: 'Recommended',
                              sectionKey: 'recommended',
                              movies: recommended,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                        ]),
                      );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
