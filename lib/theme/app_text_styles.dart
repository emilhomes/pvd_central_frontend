import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Estilos de texto padrão, espelhando os tokens `fontSize` do design
/// system original (display-lg, headline-lg, title-lg, body-lg/md,
/// label-lg/md).
///
/// Requer o pacote `google_fonts` no pubspec.yaml:
///   google_fonts: ^6.2.1
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _base({
    required double fontSize,
    required double height,
    required FontWeight weight,
    double? letterSpacing,
    Color color = AppColors.onSurface,
  }) {
    return GoogleFonts.hankenGrotesk(
      fontSize: fontSize,
      height: height / fontSize,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextStyle displayLg({Color? color}) => _base(
        fontSize: 45,
        height: 52,
        weight: FontWeight.w700,
        letterSpacing: -0.9, // -0.02em de 45px
        color: color ?? AppColors.onSurface,
      );

  static TextStyle headlineLg({Color? color}) => _base(
        fontSize: 32,
        height: 40,
        weight: FontWeight.w600,
        color: color ?? AppColors.onSurface,
      );

  static TextStyle headlineLgMobile({Color? color}) => _base(
        fontSize: 28,
        height: 36,
        weight: FontWeight.w600,
        color: color ?? AppColors.onSurface,
      );

  static TextStyle titleLg({Color? color}) => _base(
        fontSize: 22,
        height: 28,
        weight: FontWeight.w500,
        color: color ?? AppColors.onSurface,
      );

  static TextStyle bodyLg({Color? color}) => _base(
        fontSize: 16,
        height: 24,
        weight: FontWeight.w400,
        color: color ?? AppColors.onSurface,
      );

  static TextStyle bodyMd({Color? color}) => _base(
        fontSize: 14,
        height: 20,
        weight: FontWeight.w400,
        color: color ?? AppColors.onSurfaceVariant,
      );

  static TextStyle labelLg({Color? color}) => _base(
        fontSize: 14,
        height: 20,
        weight: FontWeight.w600,
        letterSpacing: 0.1,
        color: color ?? AppColors.onSurface,
      );

  static TextStyle labelMd({Color? color}) => _base(
        fontSize: 12,
        height: 16,
        weight: FontWeight.w600,
        color: color ?? AppColors.onSurfaceVariant,
      );
}
