import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/size_config.dart';
import '../../domain/entities/movie.dart';
import 'movie_poster_card.dart';

/// Horizontal movie shelf with section title, chevron button, and lazy
/// [ListView.separated] builder matching Screen 1.
class MovieSectionRow extends StatelessWidget {
  const MovieSectionRow({
    super.key,
    required this.title,
    required this.sectionKey,
    required this.movies,
    required this.sizeConfig,
    required this.onMovieTap,
    required this.onSeeAllTap,
  });

  final String title;
  final String sectionKey;
  final List<Movie> movies;
  final SizeConfig sizeConfig;
  final void Function(Movie movie, String heroTag) onMovieTap;
  final VoidCallback onSeeAllTap;

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: sizeConfig.horizontalPadding,
            right: sizeConfig.horizontalPadding - AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.sectionTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(
                width: AppSpacing.minTouchTarget,
                height: AppSpacing.minTouchTarget,
                child: IconButton(
                  onPressed: onSeeAllTap,
                  tooltip: 'Browse all $title',
                  icon: const Icon(
                    Icons.chevron_right_rounded,
                    size: 24,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          height: sizeConfig.posterListHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: sizeConfig.horizontalPadding,
            ),
            itemCount: movies.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final movie = movies[index];
              final heroTag = 'movie_hero_${sectionKey}_${movie.id}';
              return MoviePosterCard(
                movie: movie,
                heroTag: heroTag,
                sizeConfig: sizeConfig,
                onTap: () => onMovieTap(movie, heroTag),
              );
            },
          ),
        ),
      ],
    );
  }
}
