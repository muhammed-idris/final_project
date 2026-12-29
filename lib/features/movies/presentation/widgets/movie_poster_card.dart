import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/size_config.dart';
import '../../domain/entities/movie.dart';
import 'custom_movie_image.dart';
import 'movie_star_rating.dart';

/// Portrait movie card matching Screen 1's "My List" and "Recommended" shelves.
class MoviePosterCard extends StatelessWidget {
  const MoviePosterCard({
    super.key,
    required this.movie,
    required this.heroTag,
    required this.sizeConfig,
    required this.onTap,
    this.width,
  });

  final Movie movie;
  final String heroTag;
  final SizeConfig sizeConfig;
  final VoidCallback onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final cardWidth = width ?? sizeConfig.posterCardWidth;
    final finiteWidth = (cardWidth.isFinite && cardWidth > 0)
        ? cardWidth
        : sizeConfig.posterCardWidth;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final rawCacheW = finiteWidth * dpr;
    final rawCacheH = (finiteWidth / AppSpacing.posterAspectRatio) * dpr;
    final cacheW = rawCacheW.isFinite ? rawCacheW.round().clamp(185, 420) : 278;
    final cacheH = rawCacheH.isFinite ? rawCacheH.round().clamp(278, 630) : 417;

    return SizedBox(
      width: cardWidth,
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AspectRatio(
                aspectRatio: AppSpacing.posterAspectRatio,
                child: Hero(
                  tag: heroTag,
                  child: CustomMovieImage(
                    imageUrl: movie.preferredPosterUrl,
                    memCacheWidth: cacheW,
                    memCacheHeight: cacheH,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                child: Text(
                  movie.title,
                  style: AppTextStyles.cardTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              MovieStarRating(
                rating: movie.starRating,
                starSize: sizeConfig.isCompactPhone ? 13 : 15,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
