import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/size_config.dart';
import '../../domain/entities/movie.dart';
import '../cubit/movies_state.dart';
import 'movie_poster_card.dart';

/// Bottom sheet allowing the user to sort Now Playing movies interactively.
class SortFilterBottomSheet extends StatelessWidget {
  const SortFilterBottomSheet({
    super.key,
    required this.selectedOption,
    required this.onSelected,
    required this.onRefresh,
  });

  final MovieSortOption selectedOption;
  final ValueChanged<MovieSortOption> onSelected;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Sort Movies',
                  style: AppTextStyles.sectionTitle,
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onRefresh();
                  },
                  icon: const Icon(
                    Icons.refresh_rounded,
                    size: 18,
                    color: AppColors.ctaYellow,
                  ),
                  label: const Text(
                    'Refresh',
                    style: TextStyle(
                      color: AppColors.ctaYellow,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            ...MovieSortOption.values.map((option) {
              final isSelected = option == selectedOption;
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                ),
                minVerticalPadding: AppSpacing.sm,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                title: Text(
                  option.label,
                  style: isSelected
                      ? AppTextStyles.userName.copyWith(
                          color: AppColors.ctaYellow,
                        )
                      : AppTextStyles.cardTitle,
                ),
                trailing: isSelected
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.ctaYellow,
                      )
                    : null,
                onTap: () {
                  onSelected(option);
                  Navigator.of(context).pop();
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}

/// Expandable modal grid sheet for browsing all movies in a Screen 1 shelf
/// cleanly without adding unused extra routes.
class SectionMoviesSheet extends StatelessWidget {
  const SectionMoviesSheet({
    super.key,
    required this.title,
    required this.sectionKey,
    required this.movies,
    required this.onMovieTap,
  });

  final String title;
  final String sectionKey;
  final List<Movie> movies;
  final void Function(Movie movie, String heroTag) onMovieTap;

  @override
  Widget build(BuildContext context) {
    final sizeConfig = SizeConfig.of(context);
    final crossAxisCount = sizeConfig.isLargeScreen
        ? 4
        : sizeConfig.isCompactPhone
            ? 2
            : 3;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  sizeConfig.horizontalPadding,
                  AppSpacing.md,
                  sizeConfig.horizontalPadding - AppSpacing.sm,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppTextStyles.sectionTitle,
                      ),
                    ),
                    SizedBox(
                      width: AppSpacing.minTouchTarget,
                      height: AppSpacing.minTouchTarget,
                      child: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: 'Close',
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.divider),
              Expanded(
                child: GridView.builder(
                  controller: scrollController,
                  padding: EdgeInsets.all(sizeConfig.horizontalPadding),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: AppSpacing.sm,
                    mainAxisSpacing: AppSpacing.md,
                    childAspectRatio: 0.54,
                  ),
                  itemCount: movies.length,
                  itemBuilder: (context, index) {
                    final movie = movies[index];
                    final heroTag = 'movie_hero_sheet_${sectionKey}_${movie.id}';
                    return MoviePosterCard(
                      movie: movie,
                      heroTag: heroTag,
                      sizeConfig: sizeConfig,
                      width: double.infinity,
                      onTap: () {
                        Navigator.of(context).pop();
                        onMovieTap(movie, heroTag);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
