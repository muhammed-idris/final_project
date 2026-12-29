import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/size_config.dart';
import '../../domain/entities/movie.dart';
import 'custom_movie_image.dart';

/// Peeking horizontal hero banner slider with animated indicator dots matching
/// Screen 1 of the Figma design.
class FeaturedMovieCarousel extends StatefulWidget {
  const FeaturedMovieCarousel({
    super.key,
    required this.movies,
    required this.sizeConfig,
    required this.onMovieTap,
  });

  final List<Movie> movies;
  final SizeConfig sizeConfig;
  final void Function(Movie movie, String heroTag) onMovieTap;

  @override
  State<FeaturedMovieCarousel> createState() => _FeaturedMovieCarouselState();
}

class _FeaturedMovieCarouselState extends State<FeaturedMovieCarousel> {
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: AppSpacing.carouselViewportFraction,
    );
  }

  @override
  void didUpdateWidget(covariant FeaturedMovieCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_currentIndex >= widget.movies.length && widget.movies.isNotEmpty) {
      _currentIndex = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.movies.isEmpty) {
      return const SizedBox.shrink();
    }

    final cardHeight = widget.sizeConfig.featuredCardHeight;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheW = (widget.sizeConfig.screenWidth *
            AppSpacing.carouselViewportFraction *
            dpr)
        .round()
        .clamp(240, 640);
    final cacheH = (cardHeight * dpr).round().clamp(140, 420);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: cardHeight,
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.movies.length,
            onPageChanged: (index) {
              if (_currentIndex != index) {
                setState(() => _currentIndex = index);
              }
            },
            itemBuilder: (context, index) {
              final movie = widget.movies[index];
              final heroTag = 'movie_hero_featured_${movie.id}';
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: _FeaturedMovieCard(
                  movie: movie,
                  heroTag: heroTag,
                  memCacheWidth: cacheW,
                  memCacheHeight: cacheH,
                  onTap: () => widget.onMovieTap(movie, heroTag),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _CarouselIndicatorDots(
          count: widget.movies.length,
          activeIndex: _currentIndex,
        ),
      ],
    );
  }
}

class _FeaturedMovieCard extends StatelessWidget {
  const _FeaturedMovieCard({
    required this.movie,
    required this.heroTag,
    required this.memCacheWidth,
    required this.memCacheHeight,
    required this.onTap,
  });

  final Movie movie;
  final String heroTag;
  final int memCacheWidth;
  final int memCacheHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: heroTag,
              child: CustomMovieImage(
                imageUrl: movie.preferredBannerUrl,
                memCacheWidth: memCacheWidth,
                memCacheHeight: memCacheHeight,
                placeholderIconSize: 40,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.scrimDark,
                    AppColors.scrimMedium,
                    AppColors.scrimDark,
                  ],
                  stops: [0.0, 0.45, 1.0],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              movie.title,
                              style: AppTextStyles.featuredTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              movie.formattedGenres,
                              style: AppTextStyles.featuredMeta,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              movie.formattedFullDate,
                              style: AppTextStyles.featuredMeta,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: AppColors.starYellow,
                          ),
                          const SizedBox(width: AppSpacing.xxs),
                          Text(
                            movie.formattedStarRating,
                            style: AppTextStyles.ratingBadge,
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          '${movie.releaseYear}, ${movie.languageName}',
                          style: AppTextStyles.featuredMeta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                          color: AppColors.accentRed,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          size: 22,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CarouselIndicatorDots extends StatelessWidget {
  const _CarouselIndicatorDots({
    required this.count,
    required this.activeIndex,
  });

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(count, (index) {
        final isActive = index == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isActive ? 26 : 12,
          height: 5,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.indicatorActive
                : AppColors.indicatorInactive,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          ),
        );
      }),
    );
  }
}
