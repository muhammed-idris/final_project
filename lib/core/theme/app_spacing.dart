/// Centralized spacing, border-radius, and layout tokens derived from Figma.
abstract final class AppSpacing {
  // Spacing Scale
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;

  // Border Radii
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 14.0;
  static const double radiusPill = 999.0;

  // Component Proportions & Accessibility
  static const double minTouchTarget = 48.0;
  static const double posterAspectRatio = 2 / 3;
  static const double featuredAspectRatio = 16 / 9;
  static const double carouselViewportFraction = 0.82;
}
