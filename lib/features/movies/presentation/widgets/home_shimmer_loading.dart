import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/size_config.dart';

/// Skeleton loading placeholder matching the exact card dimensions of Screen 1.
class HomeShimmerLoading extends StatelessWidget {
  const HomeShimmerLoading({
    super.key,
    required this.sizeConfig,
  });

  final SizeConfig sizeConfig;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = sizeConfig.horizontalPadding;
    final bannerWidth = sizeConfig.screenWidth * AppSpacing.carouselViewportFraction;
    final bannerHeight = sizeConfig.featuredCardHeight;

    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Featured carousel shimmer with peeking side slivers
          SizedBox(
            height: bannerHeight,
            child: Row(
              children: [
                const _ShimmerPeekSliver(isLeft: true),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Container(
                    width: bannerWidth,
                    height: bannerHeight,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerBase,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                const _ShimmerPeekSliver(isLeft: false),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Carousel indicator dots shimmer
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List<Widget>.generate(5, (index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: index == 0 ? 26 : 12,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.shimmerBase,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              );
            }),
          ),
          SizedBox(height: sizeConfig.sectionGap),
          _ShimmerSectionRow(
            horizontalPadding: horizontalPadding,
            sizeConfig: sizeConfig,
          ),
          SizedBox(height: sizeConfig.sectionGap),
          _ShimmerSectionRow(
            horizontalPadding: horizontalPadding,
            sizeConfig: sizeConfig,
          ),
        ],
      ),
    );
  }
}

class _ShimmerPeekSliver extends StatelessWidget {
  const _ShimmerPeekSliver({required this.isLeft});

  final bool isLeft;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      decoration: BoxDecoration(
        color: AppColors.shimmerBase,
        borderRadius: BorderRadius.horizontal(
          right: isLeft
              ? const Radius.circular(AppSpacing.radiusLg)
              : Radius.zero,
          left: isLeft
              ? Radius.zero
              : const Radius.circular(AppSpacing.radiusLg),
        ),
      ),
    );
  }
}

class _ShimmerSectionRow extends StatelessWidget {
  const _ShimmerSectionRow({
    required this.horizontalPadding,
    required this.sizeConfig,
  });

  final double horizontalPadding;
  final SizeConfig sizeConfig;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 120,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.shimmerBase,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
                ),
              ),
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.shimmerBase,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: sizeConfig.posterListHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            itemCount: 4,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (_, _) {
              return SizedBox(
                width: sizeConfig.posterCardWidth,
                child: Column(
                  children: [
                    AspectRatio(
                      aspectRatio: AppSpacing.posterAspectRatio,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.shimmerBase,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      width: sizeConfig.posterCardWidth * 0.72,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.shimmerBase,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusXs),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      width: sizeConfig.posterCardWidth * 0.56,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.shimmerBase,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusXs),
                      ),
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
