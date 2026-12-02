import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tipografía de ParkinGo basada en Inter
/// Según el diseño Material Design 3
class AppTypography {
  AppTypography._();

  // Font Family Base
  static String get fontFamily => GoogleFonts.inter().fontFamily!;

  // Display Styles
  static TextStyle displayLarge = GoogleFonts.inter(
    fontSize: 34,
    height: 41 / 34,
    letterSpacing: -0.02 * 34,
    fontWeight: FontWeight.w700,
  );

  // Headline Styles
  static TextStyle headlineLarge = GoogleFonts.inter(
    fontSize: 28,
    height: 34 / 28,
    letterSpacing: -0.015 * 28,
    fontWeight: FontWeight.w700,
  );

  static TextStyle headlineLargeMobile = GoogleFonts.inter(
    fontSize: 24,
    height: 30 / 24,
    letterSpacing: -0.01 * 24,
    fontWeight: FontWeight.w700,
  );

  static TextStyle headlineMedium = GoogleFonts.inter(
    fontSize: 20,
    height: 25 / 20,
    letterSpacing: -0.01 * 20,
    fontWeight: FontWeight.w600,
  );

  // Title Styles
  static TextStyle titleSmall = GoogleFonts.inter(
    fontSize: 17,
    height: 22 / 17,
    letterSpacing: -0.005 * 17,
    fontWeight: FontWeight.w600,
  );

  // Body Styles
  static TextStyle bodyLarge = GoogleFonts.inter(
    fontSize: 17,
    height: 22 / 17,
    letterSpacing: -0.003 * 17,
    fontWeight: FontWeight.w400,
  );

  static TextStyle bodyMedium = GoogleFonts.inter(
    fontSize: 15,
    height: 20 / 15,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
  );

  // Label Styles
  static TextStyle labelLarge = GoogleFonts.inter(
    fontSize: 13,
    height: 18 / 13,
    letterSpacing: 0.01 * 13,
    fontWeight: FontWeight.w600,
  );

  static TextStyle labelMedium = GoogleFonts.inter(
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.02 * 12,
    fontWeight: FontWeight.w500,
  );

  // Caption Styles
  static TextStyle captionSmall = GoogleFonts.inter(
    fontSize: 11,
    height: 13 / 11,
    letterSpacing: 0.03 * 11,
    fontWeight: FontWeight.w500,
  );

  // Currency Display (usado para montos grandes)
  static TextStyle currencyDisplay = GoogleFonts.inter(
    fontSize: 28,
    height: 32 / 28,
    letterSpacing: -0.02 * 28,
    fontWeight: FontWeight.w800,
  );

  /// Método helper para crear TextTheme completo
  static TextTheme get textTheme => TextTheme(
        displayLarge: displayLarge,
        headlineLarge: headlineLarge,
        headlineMedium: headlineMedium,
        titleSmall: titleSmall,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        labelLarge: labelLarge,
        labelMedium: labelMedium,
        // Mapeo adicional de estilos comunes
        displayMedium: headlineLargeMobile,
        bodySmall: captionSmall,
      );
}
