import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Polished Error and Empty state views for Screen 1 with comfortable touch targets.
class HomeStateView extends StatelessWidget {
  const HomeStateView.error({
    super.key,
    required this.message,
    required this.onAction,
  })  : icon = Icons.cloud_off_rounded,
        iconColor = AppColors.error,
        title = 'Unable to load movies',
        actionLabel = 'Retry';

  const HomeStateView.empty({
    super.key,
    required bool isFiltered,
    required this.onAction,
  })  : icon = isFiltered ? Icons.search_off_rounded : Icons.movie_outlined,
        iconColor = AppColors.textSecondary,
        title = isFiltered ? 'No matching movies' : 'No movies now playing',
        message = isFiltered
            ? 'Try a different title or genre keyword, or clear your filters.'
            : 'There are currently no now-playing movies available from TMDB.',
        actionLabel = isFiltered ? 'Clear Filters' : 'Refresh';

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 34,
              color: iconColor,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: AppTextStyles.stateTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            message,
            style: AppTextStyles.stateSubtitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: 180,
            height: AppSpacing.minTouchTarget,
            child: ElevatedButton(
              onPressed: onAction,
              child: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}
