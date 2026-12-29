import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/size_config.dart';

/// Screen 1 top header matching the Figma profile avatar, greeting, name,
/// and right-aligned staggered 3-bar menu icon.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.sizeConfig,
    required this.onMenuTap,
    this.greeting = 'Welcome back',
    this.userName = 'Marwan',
  });

  final SizeConfig sizeConfig;
  final VoidCallback onMenuTap;
  final String greeting;
  final String userName;

  @override
  Widget build(BuildContext context) {
    final avatarSize = sizeConfig.avatarSize;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sizeConfig.horizontalPadding),
      child: Row(
        children: [
          _ProfileAvatar(size: avatarSize),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  greeting,
                  style: AppTextStyles.greetingLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  userName,
                  style: AppTextStyles.userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(
            width: AppSpacing.minTouchTarget,
            height: AppSpacing.minTouchTarget,
            child: IconButton(
              onPressed: onMenuTap,
              tooltip: 'Sort and filter movies',
              padding: EdgeInsets.zero,
              icon: const _StaggeredMenuIcon(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surfaceElevated,
        border: Border.all(
          color: AppColors.border,
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.person_rounded,
        size: size * 0.56,
        color: AppColors.textPrimary,
      ),
    );
  }
}

/// Right-aligned 3-bar descending menu icon faithfully matching Screen 1.
class _StaggeredMenuIcon extends StatelessWidget {
  const _StaggeredMenuIcon();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: const [
        _MenuBar(width: 22),
        SizedBox(height: 4),
        _MenuBar(width: 15),
        SizedBox(height: 4),
        _MenuBar(width: 9),
      ],
    );
  }
}

class _MenuBar extends StatelessWidget {
  const _MenuBar({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 2.5,
      decoration: BoxDecoration(
        color: AppColors.textMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
    );
  }
}
