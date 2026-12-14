import 'package:material_ui/material_ui.dart';

/// Canonical Astromett Cosmic Match color tokens from `astromett_design_system.md`
/// and the source HTML Tailwind configuration.
abstract final class AppColors {
  // Brand & Accents
  static const Color lavenderMist = Color(0xFFF0DBFF);
  static const Color pinkishViolet = Color(0xFFC42CD7);
  static const Color deepPurple = Color(0xFF490080);
  static const Color cosmicCoral = Color(0xFFF66018);

  // Semantic Status
  static const Color success = Color(0xFF15803D);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // Light Theme Primary & Secondary
  static const Color primary = Color(0xFF6200A9);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF7E22CE);
  static const Color onPrimaryContainer = Color(0xFFF0DBFF);

  static const Color secondary = Color(0xFFA400B7);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFFD6FB);
  static const Color onSecondaryContainer = Color(0xFF580063);

  static const Color tertiary = Color(0xFF772700);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFFFDBCE);
  static const Color onTertiaryContainer = Color(0xFF5A1C00);

  // Surfaces & Neutrals
  static const Color background = Color(0xFFFBF8FD);
  static const Color onBackground = Color(0xFF1B1B1F);
  static const Color surface = Color(0xFFFBF8FD);
  static const Color surfaceDim = Color(0xFFDCD9DE);
  static const Color surfaceBright = Color(0xFFFFFFFF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF5F2F7);
  static const Color surfaceContainer = Color(0xFFF0EDF2);
  static const Color surfaceContainerHigh = Color(0xFFEAE7EC);
  static const Color surfaceContainerHighest = Color(0xFFE4E1E6);
  static const Color onSurface = Color(0xFF1B1B1F);
  static const Color surfaceVariant = Color(0xFFECDEF3);
  static const Color onSurfaceVariant = Color(0xFF4C4354);

  // Borders & Inverse
  static const Color outline = Color(0xFF7E7385);
  static const Color outlineVariant = Color(0xFFCFC2D6);
  static const Color inverseSurface = Color(0xFF303034);
  static const Color inverseOnSurface = Color(0xFFF2F0F5);
  static const Color inversePrimary = Color(0xFFDDB8FF);

  // Elevation & Scrim
  static const Color shadow = Color(0xFF000000);
  static const Color ambientShadow = Color(0x14490080); // rgba(73, 0, 128, 0.08)
  static const Color scrim = Color(0xFF000000);
}
