import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../constants/app_constants.dart';

/// Botón personalizado de ParkinGo con variantes
enum ParkingoButtonVariant {
  primary,
  secondary,
  outlined,
  text,
}

enum ParkingoButtonSize {
  small,
  medium,
  large,
}

class ParkingoButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ParkingoButtonVariant variant;
  final ParkingoButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  const ParkingoButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = ParkingoButtonVariant.primary,
    this.size = ParkingoButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;

    // Determinar colores según variante
    Color backgroundColor;
    Color foregroundColor;
    BorderSide? border;

    switch (variant) {
      case ParkingoButtonVariant.primary:
        backgroundColor = AppColors.primaryContainer;
        foregroundColor = AppColors.onPrimary;
        border = null;
        break;
      case ParkingoButtonVariant.secondary:
        backgroundColor = AppColors.secondaryContainer;
        foregroundColor = AppColors.onSecondaryContainer;
        border = null;
        break;
      case ParkingoButtonVariant.outlined:
        backgroundColor = Colors.transparent;
        foregroundColor = AppColors.primary;
        border = const BorderSide(color: AppColors.outline);
        break;
      case ParkingoButtonVariant.text:
        backgroundColor = Colors.transparent;
        foregroundColor = AppColors.primary;
        border = null;
        break;
    }

    // Determinar dimensiones según tamaño
    double height;
    EdgeInsets padding;
    TextStyle textStyle;

    switch (size) {
      case ParkingoButtonSize.small:
        height = 40;
        padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
        textStyle = AppTypography.labelLarge;
        break;
      case ParkingoButtonSize.medium:
        height = 48;
        padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 12);
        textStyle = AppTypography.titleSmall;
        break;
      case ParkingoButtonSize.large:
        height = 56;
        padding = const EdgeInsets.symmetric(horizontal: 32, vertical: 16);
        textStyle = AppTypography.titleSmall;
        break;
    }

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: height,
      child: ElevatedButton(
        onPressed: isDisabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          disabledBackgroundColor: AppColors.surfaceContainerHigh,
          disabledForegroundColor: AppColors.onSurfaceVariant,
          elevation: 0,
          padding: padding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusLg),
            side: border ?? BorderSide.none,
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
                ),
              )
            : icon != null
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: AppConstants.iconSizeMd),
                      const SizedBox(width: AppConstants.spaceSm),
                      Text(text, style: textStyle),
                    ],
                  )
                : Text(text, style: textStyle),
      ),
    );
  }
}
