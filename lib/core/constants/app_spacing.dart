/// Spacing, border radius, layout widths, and responsive breakpoints
/// matching `astromett_design_system.md` and the source HTML Tailwind config.
abstract final class AppSpacing {
  // Spacing Scale
  static const double gutterXs = 4.0;
  static const double gutterSm = 8.0;
  static const double gutterMd = 16.0;
  static const double gutterLg = 24.0;
  static const double gutterXl = 32.0;
  static const double section = 64.0;
  static const double pageMargin = 24.0;

  // Border Radii
  static const double radiusSm = 6.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusFull = 9999.0;

  // Container Max Widths (matching Tailwind max-w-5xl, max-w-3xl, max-w-lg)
  static const double maxWidthContent = 1024.0; // max-w-5xl
  static const double maxWidthNarrow = 768.0; // max-w-3xl
  static const double maxWidthFormCard = 512.0; // max-w-lg

  // Responsive Breakpoints (matching Tailwind sm, md, lg)
  static const double breakpointSm = 640.0;
  static const double breakpointMd = 768.0;
  static const double breakpointLg = 1024.0;

  // Durations
  static const Duration stateChangeDuration = Duration(milliseconds: 150);
  static const Duration surfaceEnterDuration = Duration(milliseconds: 280);
}
