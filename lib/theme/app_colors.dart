import 'package:flutter/material.dart';

/// Paleta de cores padrão do PDV — Central das Bebidas.
///
/// Extraída diretamente dos tokens Material 3 (M3) usados nos protótipos
/// HTML/Tailwind originais, para manter 100% de fidelidade visual entre
/// web (referência) e o app Flutter (desktop + mobile).
class AppColors {
  AppColors._();

  // Primary
  static const primary = Color(0xFF875200);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFFDD8B12);
  static const onPrimaryContainer = Color(0xFF4E2D00);
  static const primaryFixed = Color(0xFFFFDDBA);
  static const primaryFixedDim = Color(0xFFFFB867);
  static const onPrimaryFixed = Color(0xFF2B1700);
  static const onPrimaryFixedVariant = Color(0xFF673D00);
  static const inversePrimary = Color(0xFFFFB867);

  // Secondary
  static const secondary = Color(0xFF7F5700);
  static const onSecondary = Color(0xFFFFFFFF);
  static const secondaryContainer = Color(0xFFFFBE4C);
  static const onSecondaryContainer = Color(0xFF724D00);
  static const secondaryFixed = Color(0xFFFFDEAE);
  static const secondaryFixedDim = Color(0xFFFCBB4A);
  static const onSecondaryFixed = Color(0xFF281900);
  static const onSecondaryFixedVariant = Color(0xFF604100);

  // Tertiary
  static const tertiary = Color(0xFF00658F);
  static const onTertiary = Color(0xFFFFFFFF);
  static const tertiaryContainer = Color(0xFF15A8E9);
  static const onTertiaryContainer = Color(0xFF003953);
  static const tertiaryFixed = Color(0xFFC7E7FF);
  static const tertiaryFixedDim = Color(0xFF85CFFF);
  static const onTertiaryFixed = Color(0xFF001E2E);
  static const onTertiaryFixedVariant = Color(0xFF004C6C);

  // Error
  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF93000A);

  // Surface
  static const surface = Color(0xFFFFF8F4);
  static const onSurface = Color(0xFF221A12);
  static const surfaceDim = Color(0xFFE7D7CB);
  static const surfaceBright = Color(0xFFFFF8F4);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFFFF1E6);
  static const surfaceContainer = Color(0xFFFBEBDE);
  static const surfaceContainerHigh = Color(0xFFF5E5D8);
  static const surfaceContainerHighest = Color(0xFFEFE0D3);
  static const onSurfaceVariant = Color(0xFF534435);
  static const surfaceVariant = Color(0xFFEFE0D3);
  static const surfaceTint = Color(0xFF875200);

  // Outline
  static const outline = Color(0xFF867463);
  static const outlineVariant = Color(0xFFD8C3AF);

  // Inverse / background
  static const inverseSurface = Color(0xFF382F26);
  static const inverseOnSurface = Color(0xFFFEEEE1);
  static const background = Color(0xFFFFF8F4);
  static const onBackground = Color(0xFF221A12);

  // Cores de status usadas pontualmente nas telas
  // (ex.: badges "Em dia" / "Limite Excedido" em Clientes e Fiado)
  static const statusOkBg = Color(0xFFDCFCE7);
  static const statusOkFg = Color(0xFF166534);
  static const statusDebitFg = Color(0xFFDC2626);
  static const statusCreditFg = Color(0xFF16A34A);
}
