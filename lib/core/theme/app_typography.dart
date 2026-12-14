import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// Typography tokens matching `astromett_design_system.md` and the source HTML.
abstract final class AppTypography {
  static TextStyle displayLg({Color color = AppColors.onSurface}) =>
      GoogleFonts.playfairDisplay(
        fontSize: 56,
        fontWeight: FontWeight.w700,
        height: 64 / 56,
        letterSpacing: -0.5,
        color: color,
      );

  static TextStyle displayLgMobile({Color color = AppColors.onSurface}) =>
      GoogleFonts.playfairDisplay(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 40 / 32,
        letterSpacing: -0.25,
        color: color,
      );

  static TextStyle headlineLg({Color color = AppColors.onSurface}) =>
      GoogleFonts.playfairDisplay(
        fontSize: 40,
        fontWeight: FontWeight.w600,
        height: 48 / 40,
        letterSpacing: -0.25,
        color: color,
      );

  static TextStyle headlineLgMobile({Color color = AppColors.onSurface}) =>
      GoogleFonts.playfairDisplay(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 34 / 28,
        letterSpacing: -0.15,
        color: color,
      );

  static TextStyle headlineMd({Color color = AppColors.onSurface}) =>
      GoogleFonts.playfairDisplay(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 36 / 28,
        letterSpacing: 0,
        color: color,
      );

  /// Editorial serif variant used in HTML where `font-headline text-title-lg` is applied
  /// (card titles and legal section headings).
  static TextStyle headlineTitleLg({Color color = AppColors.onSurface}) =>
      GoogleFonts.playfairDisplay(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 28 / 22,
        letterSpacing: 0,
        color: color,
      );

  /// Editorial serif variant used in HTML where `font-headline text-title-md` is applied
  /// (navbar and footer brand wordmark).
  static TextStyle headlineTitleMd({
    Color color = AppColors.onSurface,
    double letterSpacing = 0.4,
  }) =>
      GoogleFonts.playfairDisplay(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
        letterSpacing: letterSpacing,
        color: color,
      );

  static TextStyle titleLg({Color color = AppColors.onSurface}) =>
      GoogleFonts.raleway(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 28 / 22,
        letterSpacing: 0,
        color: color,
      );

  static TextStyle titleMd({Color color = AppColors.onSurface}) =>
      GoogleFonts.raleway(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle bodyLg({
    Color color = AppColors.onSurfaceVariant,
    FontWeight fontWeight = FontWeight.w400,
  }) =>
      GoogleFonts.raleway(
        fontSize: 18,
        fontWeight: fontWeight,
        height: 28 / 18,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle bodyMd({
    Color color = AppColors.onSurfaceVariant,
    FontWeight fontWeight = FontWeight.w400,
  }) =>
      GoogleFonts.raleway(
        fontSize: 15,
        fontWeight: fontWeight,
        height: 24 / 15,
        letterSpacing: 0.15,
        color: color,
      );

  static TextStyle labelLg({
    Color color = AppColors.onSurface,
    FontWeight fontWeight = FontWeight.w600,
  }) =>
      GoogleFonts.raleway(
        fontSize: 14,
        fontWeight: fontWeight,
        height: 20 / 14,
        letterSpacing: 0.25,
        color: color,
      );

  static TextStyle labelSm({
    Color color = AppColors.onSurfaceVariant,
    double letterSpacing = 0.4,
  }) =>
      GoogleFonts.raleway(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: letterSpacing,
        color: color,
      );

  static TextStyle monoMd({Color color = AppColors.onSurface}) =>
      GoogleFonts.redHatMono(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 20 / 14,
        letterSpacing: 0,
        color: color,
      );
}
