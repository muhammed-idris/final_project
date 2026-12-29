import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Five-star rating bar matching Screen 1's poster card star strip.
class MovieStarRating extends StatelessWidget {
  const MovieStarRating({
    super.key,
    required this.rating,
    this.starSize = 16,
    this.spacing = 2,
  });

  /// Normalized 0.0 to 5.0 rating value.
  final double rating;
  final double starSize;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final clamped = rating.clamp(0.0, 5.0);
    return Semantics(
      label: '${clamped.toStringAsFixed(1)} out of 5 stars',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: List<Widget>.generate(5, (index) {
          final IconData icon;
          if (clamped >= index + 0.75) {
            icon = Icons.star_rounded;
          } else if (clamped >= index + 0.25) {
            icon = Icons.star_half_rounded;
          } else {
            icon = Icons.star_outline_rounded;
          }
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing / 2),
            child: Icon(
              icon,
              size: starSize,
              color: AppColors.starYellow,
            ),
          );
        }),
      ),
    );
  }
}
