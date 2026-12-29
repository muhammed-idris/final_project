import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/size_config.dart';
import '../../domain/entities/movie.dart';
import 'custom_movie_image.dart';

/// Top hero banner for Screen 3 matching Figma's full-bleed poster,
/// back & share overlays, centered red play action, bottom-right meta badge,
/// and smooth gradient blend into the dark surface.
class MovieDetailsHero extends StatelessWidget {
  const MovieDetailsHero({
    super.key,
    required this.movie,
    required this.heroTag,
    required this.sizeConfig,
    required this.onBackTap,
    required this.onShareTap,
    required this.onPlayTap,
  });

  final Movie movie;
  final String heroTag;
  final SizeConfig sizeConfig;
  final VoidCallback onBackTap;
  final VoidCallback onShareTap;
  final VoidCallback onPlayTap;

  @override
  Widget build(BuildContext context) {
    final heroHeight = sizeConfig.detailsHeroHeight;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheW = (sizeConfig.screenWidth * dpr).round().clamp(280, 740);
    final cacheH = (heroHeight * dpr).round().clamp(320, 920);

    return SizedBox(
      width: double.infinity,
      height: heroHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Hero(
            tag: heroTag,
            child: CustomMovieImage(
              imageUrl: movie.preferredPosterUrl,
              memCacheWidth: cacheW,
              memCacheHeight: cacheH,
              placeholderIconSize: 48,
            ),
          ),
          // Subtle top scrim for Back/Share icon readability
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.scrimDark,
                  AppColors.transparent,
                ],
                stops: [0.0, 0.28],
              ),
            ),
          ),
          // Smooth bottom fade into Screen 3's dark scaffold background
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.transparent,
                  AppColors.scrimLight,
                  AppColors.background,
                ],
                stops: [0.55, 0.80, 1.0],
              ),
            ),
          ),
          // Top action bar (Back + Share) inside safe top inset
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: sizeConfig.horizontalPadding - AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: AppSpacing.minTouchTarget,
                      height: AppSpacing.minTouchTarget,
                      child: IconButton(
                        onPressed: onBackTap,
                        tooltip: 'Back',
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          size: 24,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: AppSpacing.minTouchTarget,
                      height: AppSpacing.minTouchTarget,
                      child: IconButton(
                        onPressed: onShareTap,
                        tooltip: 'Share movie link',
                        icon: const Icon(
                          Icons.share_outlined,
                          size: 22,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Centered signature red Play button
          Center(
            child: Material(
              color: AppColors.accentRed,
              shape: const CircleBorder(),
              elevation: 4,
              child: InkWell(
                onTap: onPlayTap,
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 56,
                  height: 56,
                  child: Center(
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: 32,
                      color: AppColors.background,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Bottom-right release/language indicator mirroring Screen 3
          Positioned(
            right: sizeConfig.horizontalPadding,
            bottom: AppSpacing.md,
            child: Text(
              '${movie.releaseYear} • ${movie.languageCode}',
              style: AppTextStyles.detailHeroMeta,
            ),
          ),
        ],
      ),
    );
  }
}
