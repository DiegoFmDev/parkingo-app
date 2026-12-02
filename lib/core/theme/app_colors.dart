import 'package:flutter/material.dart';

/// Colores de ParkinGo Santa Cruz extraídos del diseño oficial
/// Basado en Material Design 3 con identidad local boliviana
class AppColors {
  // Private constructor para evitar instanciación
  AppColors._();

  // Primary Colors (Verde Santa Cruz - Naturaleza y Sostenibilidad)
  static const Color primary = Color(0xFF004520);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF0D5F30);
  static const Color onPrimaryContainer = Color(0xFF8BD79B);
  static const Color primaryFixed = Color(0xFFA7F4B6);
  static const Color primaryFixedDim = Color(0xFF8BD79C);
  static const Color onPrimaryFixed = Color(0xFF00210C);
  static const Color onPrimaryFixedVariant = Color(0xFF005227);

  // Secondary Colors (Verde Brillante - Energía y Actividad)
  static const Color secondary = Color(0xFF006E2D);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFF7CF994);
  static const Color onSecondaryContainer = Color(0xFF007230);
  static const Color secondaryFixed = Color(0xFF7FFC97);
  static const Color secondaryFixedDim = Color(0xFF62DF7D);
  static const Color onSecondaryFixed = Color(0xFF002109);
  static const Color onSecondaryFixedVariant = Color(0xFF005320);

  // Tertiary Colors (Azul - Tecnología y Confianza)
  static const Color tertiary = Color(0xFF00348F);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF0048C1);
  static const Color onTertiaryContainer = Color(0xFFB3C4FF);
  static const Color tertiaryFixed = Color(0xFFDBE1FF);
  static const Color tertiaryFixedDim = Color(0xFFB4C5FF);
  static const Color onTertiaryFixed = Color(0xFF00174B);
  static const Color onTertiaryFixedVariant = Color(0xFF003EA8);

  // Error Colors
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // Surface Colors (Fondos claros)
  static const Color surface = Color(0xFFFAF8FF);
  static const Color onSurface = Color(0xFF131B2E);
  static const Color surfaceDim = Color(0xFFD2D9F4);
  static const Color surfaceBright = Color(0xFFFAF8FF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF2F3FF);
  static const Color surfaceContainer = Color(0xFFEAEDFF);
  static const Color surfaceContainerHigh = Color(0xFFE2E7FF);
  static const Color surfaceContainerHighest = Color(0xFFDAE2FD);

  // Background
  static const Color background = Color(0xFFFAF8FF);
  static const Color onBackground = Color(0xFF131B2E);

  // Surface Variant
  static const Color surfaceVariant = Color(0xFFDAE2FD);
  static const Color onSurfaceVariant = Color(0xFF404940);

  // Outline
  static const Color outline = Color(0xFF707A6F);
  static const Color outlineVariant = Color(0xFFBFC9BD);

  // Inverse Colors
  static const Color inverseSurface = Color(0xFF283044);
  static const Color inverseOnSurface = Color(0xFFEEF0FF);
  static const Color inversePrimary = Color(0xFF8BD79C);

  // Surface Tint
  static const Color surfaceTint = Color(0xFF1F6C3B);

  // Colores adicionales para casos específicos
  static const Color amber = Color(0xFFFFB300); // Para ratings/estrellas
  static const Color success = secondary; // Alias para éxito
  static const Color warning = Color(0xFFFFB300); // Advertencias
  static const Color info = tertiary; // Información

  // Gradientes comunes
  static const Gradient primaryGradient = LinearGradient(
    colors: [primary, primaryContainer, surfaceTint],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient secondaryGradient = LinearGradient(
    colors: [secondary, secondaryContainer],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Sombras personalizadas
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: onSurface.withValues(alpha: 0.05),
          blurRadius: 20,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get elevatedShadow => [
        BoxShadow(
          color: primaryContainer.withValues(alpha: 0.22),
          blurRadius: 32,
          offset: const Offset(0, 12),
        ),
      ];
}
