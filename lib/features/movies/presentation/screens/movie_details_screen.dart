import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/size_config.dart';
import '../../domain/entities/movie.dart';
import '../cubit/movies_cubit.dart';
import '../cubit/movies_state.dart';
import '../widgets/expandable_overview_text.dart';
import '../widgets/movie_details_hero.dart';
import '../widgets/movie_info_strip.dart';

/// Screen 3 (Movie Details) displaying full movie information passed cleanly
/// from Screen 1 without making redundant API requests.
class MovieDetailsScreen extends StatelessWidget {
  const MovieDetailsScreen({
    super.key,
    required this.movie,
    required this.heroTag,
  });

  final Movie movie;
  final String heroTag;

  Future<void> _copyAndNotify(
    BuildContext context, {
    required String value,
    required String message,
  }) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _showTmdbLinkSheet(BuildContext context) {
    final url = movie.tmdbWebUrl;
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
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
                Text(
                  movie.title,
                  style: AppTextStyles.sectionTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'TMDB Reference URL',
                  style: AppTextStyles.greetingLabel,
                ),
                const SizedBox(height: AppSpacing.xs),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.searchSurface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: SelectableText(
                    url,
                    style: AppTextStyles.cardTitle.copyWith(
                      color: AppColors.ctaYellow,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  height: AppSpacing.minTouchTarget,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _copyAndNotify(
                        context,
                        value: url,
                        message: 'TMDB link copied to clipboard',
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copy TMDB Link'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onPlayPressed(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Now Playing: ${movie.title} (${movie.releaseYear})',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final sizeConfig = SizeConfig.of(context);
    final horizontalPadding = sizeConfig.horizontalPadding;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MovieDetailsHero(
              movie: movie,
              heroTag: heroTag,
              sizeConfig: sizeConfig,
              onBackTap: () => Navigator.of(context).maybePop(),
              onShareTap: () => _copyAndNotify(
                context,
                value: '${movie.title} — ${movie.tmdbWebUrl}',
                message: 'Movie link copied for sharing',
              ),
              onPlayTap: () => _onPlayPressed(context),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            _MetadataChip(label: movie.ageRatingLabel),
                            _MetadataChip(label: movie.primaryGenre),
                            _MetadataChip(
                              label: movie.formattedStarRating,
                              leadingIcon: const Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: AppColors.starYellow,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      BlocBuilder<MoviesCubit, MoviesState>(
                        buildWhen: (previous, current) =>
                            previous.isFavorite(movie.id) !=
                            current.isFavorite(movie.id),
                        builder: (context, state) {
                          final isFav = state.isFavorite(movie.id);
                          return SizedBox(
                            width: AppSpacing.minTouchTarget,
                            height: AppSpacing.minTouchTarget,
                            child: IconButton(
                              onPressed: () => context
                                  .read<MoviesCubit>()
                                  .toggleFavorite(movie.id),
                              tooltip: isFav
                                  ? 'Remove from My List'
                                  : 'Add to My List',
                              icon: Icon(
                                isFav
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 26,
                                color: isFav
                                    ? AppColors.favoriteRed
                                    : AppColors.textSecondary,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    movie.title,
                    style: AppTextStyles.detailTitle,
                  ),
                  if (movie.originalTitle.isNotEmpty &&
                      movie.originalTitle != movie.title) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      movie.originalTitle,
                      style: AppTextStyles.greetingLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  ExpandableOverviewText(overview: movie.overview),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            MovieInfoStrip(
              movie: movie,
              sizeConfig: sizeConfig,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            AppSpacing.xs,
            horizontalPadding,
            AppSpacing.md,
          ),
          child: SizedBox(
            height: 50,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _showTmdbLinkSheet(context),
              child: const Text('Open TMDB'),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetadataChip extends StatelessWidget {
  const _MetadataChip({
    required this.label,
    this.leadingIcon,
  });

  final String label;
  final Widget? leadingIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingIcon != null) ...[
            leadingIcon!,
            const SizedBox(width: AppSpacing.xxs),
          ],
          Text(
            label,
            style: AppTextStyles.chipLabel,
          ),
        ],
      ),
    );
  }
}
