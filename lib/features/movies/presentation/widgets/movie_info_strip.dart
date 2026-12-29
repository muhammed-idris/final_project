import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/size_config.dart';
import '../../domain/entities/movie.dart';

/// Horizontal details card strip on Screen 3 mirroring the exact square card
/// geometry and centered caption style from Figma, powered 100% by the passed
/// TMDB [Movie] entity with zero redundant API requests.
class MovieInfoStrip extends StatelessWidget {
  const MovieInfoStrip({
    super.key,
    required this.movie,
    required this.sizeConfig,
  });

  final Movie movie;
  final SizeConfig sizeConfig;

  List<_MovieFactItem> _buildFactItems() {
    final items = <_MovieFactItem>[
      _MovieFactItem(
        icon: Icons.calendar_today_rounded,
        iconColor: AppColors.ctaYellow,
        value: movie.formattedShortDate,
        caption: 'Release',
      ),
      _MovieFactItem(
        icon: Icons.star_rounded,
        iconColor: AppColors.starYellow,
        value: '${movie.formattedTmdbScore}/10',
        caption: 'TMDB Score',
      ),
      _MovieFactItem(
        icon: Icons.how_to_vote_rounded,
        iconColor: AppColors.textPrimary,
        value: movie.formattedVoteCount,
        caption: 'Votes',
      ),
      _MovieFactItem(
        icon: Icons.language_rounded,
        iconColor: AppColors.textSecondary,
        value: movie.languageName,
        caption: 'Language',
      ),
      _MovieFactItem(
        icon: Icons.local_fire_department_rounded,
        iconColor: AppColors.showMoreRed,
        value: movie.formattedPopularity,
        caption: 'Popularity',
      ),
    ];

    for (final genre in movie.genres) {
      items.add(
        _MovieFactItem(
          icon: Icons.local_movies_rounded,
          iconColor: AppColors.indicatorActive,
          value: genre,
          caption: 'Genre',
        ),
      );
    }

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final items = _buildFactItems();
    final cardSize = sizeConfig.infoCardSize;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: sizeConfig.horizontalPadding),
          child: const Text(
            'Movie Info',
            style: AppTextStyles.sectionTitle,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: sizeConfig.infoListHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: sizeConfig.horizontalPadding,
            ),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final item = items[index];
              return SizedBox(
                width: cardSize,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: cardSize,
                      height: cardSize,
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                        border: Border.all(
                          color: AppColors.border,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            item.icon,
                            size: 24,
                            color: item.iconColor,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            item.value,
                            style: AppTextStyles.infoCardValue,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      item.caption,
                      style: AppTextStyles.infoCardCaption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MovieFactItem {
  const _MovieFactItem({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.caption,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String caption;
}
