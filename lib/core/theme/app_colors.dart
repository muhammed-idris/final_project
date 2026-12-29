import 'package:material_ui/material_ui.dart';

/// Exact color palette extracted from the Figma Movie App design (Screens 1 & 3).
/// No hardcoded hex colors are allowed outside this file.
abstract final class AppColors {
  // Backgrounds & Surfaces
  static const Color background = Color(0xFF1F1F29);
  static const Color surface = Color(0xFF282735);
  static const Color surfaceElevated = Color(0xFF312E35);
  static const Color searchSurface = Color(0xFF131217);

  // Brand & Accent Colors
  static const Color accentRed = Color(0xFFF10200);
  static const Color favoriteRed = Color(0xFFEA000D);
  static const Color showMoreRed = Color(0xFFE53945);
  static const Color starYellow = Color(0xFFF8F500);
  static const Color ctaYellow = Color(0xFFF5C618);
  static const Color onCtaYellow = Color(0xFF1F1F29);

  // Carousel Indicators
  static const Color indicatorActive = Color(0xFF4E4489);
  static const Color indicatorInactive = Color(0xFF2A283D);

  // Text Hierarchy (WCAG AA/AAA verified against dark surfaces)
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFC5C4CE);
  static const Color textMuted = Color(0xFF8E8D9B);

  // Borders & Dividers
  static const Color border = Color(0xFF353344);
  static const Color divider = Color(0xFF2E2C3C);

  // Shimmer / Skeleton Loading
  static const Color shimmerBase = Color(0xFF2A2938);
  static const Color shimmerHighlight = Color(0xFF3B394D);

  // Status & Semantic
  static const Color error = Color(0xFFFF5A5F);
  static const Color success = Color(0xFF38C976);

  // Image Overlays & Scrims
  static const Color scrimDark = Color(0xCC0D0C12);
  static const Color scrimMedium = Color(0x730D0C12);
  static const Color scrimLight = Color(0x330D0C12);
  static const Color transparent = Colors.transparent;
}
