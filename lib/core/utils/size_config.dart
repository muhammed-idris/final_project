import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/app_spacing.dart';

/// Lightweight responsive layout helper reading only the exact MediaQuery
/// aspects needed (`sizeOf`, `paddingOf`, `textScalerOf`) to avoid unnecessary
/// widget rebuilds when keyboard or unrelated media metrics change.
class SizeConfig {
  const SizeConfig._({
    required this.screenWidth,
    required this.screenHeight,
    required this.safePadding,
    required this.textScaler,
  });

  /// Reference mobile frame dimensions matching the Figma Movie App artboards.
  static const double _designWidth = 414.0;
  static const double _designHeight = 896.0;

  final double screenWidth;
  final double screenHeight;
  final EdgeInsets safePadding;
  final TextScaler textScaler;

  /// Creates a [SizeConfig] scoped to [context].
  factory SizeConfig.of(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final textScaler = MediaQuery.textScalerOf(context);
    return SizeConfig._(
      screenWidth: size.width,
      screenHeight: size.height,
      safePadding: padding,
      textScaler: textScaler,
    );
  }

  bool get isCompactPhone => screenWidth < 360;
  bool get isLargeScreen => screenWidth >= 600;

  double wp(double percent) => screenWidth * (percent / 100);
  double hp(double percent) => screenHeight * (percent / 100);

  double scaleW(double designPx, {double? min, double? max}) {
    final scaled = designPx * (screenWidth / _designWidth);
    final lower = min ?? designPx * 0.8;
    final upper = max ?? designPx * 1.25;
    return scaled.clamp(lower, upper);
  }

  double scaleH(double designPx, {double? min, double? max}) {
    final scaled = designPx * (screenHeight / _designHeight);
    final lower = min ?? designPx * 0.8;
    final upper = max ?? designPx * 1.25;
    return scaled.clamp(lower, upper);
  }

  double get horizontalPadding => scaleW(AppSpacing.lg, min: 16, max: 28);

  double get sectionGap => scaleH(AppSpacing.xl, min: 18, max: 30);

  double get avatarSize => scaleW(44, min: 38, max: 52);

  double get searchBarHeight => scaleH(52, min: 48, max: 58);

  double get featuredCardHeight => scaleH(190, min: 168, max: 230);

  double get posterCardWidth => scaleW(136, min: 112, max: 168);

  double get posterCardHeight =>
      posterCardWidth / AppSpacing.posterAspectRatio;

  /// Dynamically accounts for poster height + scaled text lines + star row
  /// so horizontal carousels never overflow on small phones or large fonts.
  double get posterListHeight {
    final titleLineHeight = math.max(20.0, textScaler.scale(14) * 1.35);
    const starRowHeight = 20.0;
    return posterCardHeight + AppSpacing.xs + titleLineHeight + AppSpacing.xxs + starRowHeight + 6;
  }

  double get detailsHeroHeight =>
      (screenHeight * 0.46).clamp(280.0, 440.0);

  double get infoCardSize => scaleW(94, min: 82, max: 116);

  double get infoListHeight {
    final captionHeight = math.max(18.0, textScaler.scale(12) * 1.4);
    return infoCardSize + AppSpacing.xs + captionHeight + 4;
  }
}
