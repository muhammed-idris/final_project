import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Performance-optimized network image widget using [CachedNetworkImage]
/// with explicit memory-cache sizing, smooth fade-in, and clean dark fallbacks.
class CustomMovieImage extends StatelessWidget {
  const CustomMovieImage({
    super.key,
    required this.imageUrl,
    required this.memCacheWidth,
    required this.memCacheHeight,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    this.placeholderIconSize = 32,
  });

  final String? imageUrl;
  final int memCacheWidth;
  final int memCacheHeight;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final double placeholderIconSize;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final Widget content;

    if (url == null || url.isEmpty) {
      content = _ImageFallback(iconSize: placeholderIconSize);
    } else {
      content = CachedNetworkImage(
        imageUrl: url,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        memCacheWidth: memCacheWidth,
        memCacheHeight: memCacheHeight,
        fadeInDuration: const Duration(milliseconds: 220),
        fadeOutDuration: const Duration(milliseconds: 120),
        placeholder: (_, _) => const _ImagePlaceholder(),
        errorWidget: (_, _, _) =>
            _ImageFallback(iconSize: placeholderIconSize),
      );
    }

    if (borderRadius == BorderRadius.zero) {
      return content;
    }
    return ClipRRect(
      borderRadius: borderRadius,
      child: content,
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surface,
      child: Center(
        child: SizedBox(
          width: AppSpacing.lg,
          height: AppSpacing.lg,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.indicatorActive,
          ),
        ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback({required this.iconSize});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surfaceElevated,
            AppColors.surface,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.movie_creation_outlined,
          size: iconSize,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}
