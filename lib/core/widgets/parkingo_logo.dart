import 'package:flutter/material.dart';

/// 🎨 Widget: Logo de ParkinGo
/// 
/// Logo reutilizable con diferentes variantes y tamaños.
/// Logo diseñado con la Cruz de Santa Cruz + Auto + Texto "ParkinGo"

enum LogoVariant {
  /// Logo completo (cruz + auto + texto)
  full,
  
  /// Solo el ícono (cruz + auto)
  iconOnly,
}

class ParkinGoLogo extends StatelessWidget {
  final double size;
  final LogoVariant variant;
  final BoxFit fit;

  const ParkinGoLogo({
    super.key,
    this.size = 80,
    this.variant = LogoVariant.full,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    // Por ahora solo tenemos una versión del logo
    // En el futuro podemos agregar variantes
    
    return Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        // Fallback si no se encuentra el logo
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: const Color(0xFF0D5F30).withOpacity(0.1),
            borderRadius: BorderRadius.circular(size * 0.15),
          ),
          child: Icon(
            Icons.local_parking,
            size: size * 0.6,
            color: const Color(0xFF0D5F30),
          ),
        );
      },
    );
  }
}

/// Widget más pequeño para usar en headers
class ParkinGoLogoSmall extends StatelessWidget {
  const ParkinGoLogoSmall({super.key});

  @override
  Widget build(BuildContext context) {
    return const ParkinGoLogo(size: 36);
  }
}

/// Widget mediano para splash o páginas principales
class ParkinGoLogoMedium extends StatelessWidget {
  const ParkinGoLogoMedium({super.key});

  @override
  Widget build(BuildContext context) {
    return const ParkinGoLogo(size: 120);
  }
}

/// Widget grande para marketing o pantallas de bienvenida
class ParkinGoLogoLarge extends StatelessWidget {
  const ParkinGoLogoLarge({super.key});

  @override
  Widget build(BuildContext context) {
    return const ParkinGoLogo(size: 200);
  }
}
