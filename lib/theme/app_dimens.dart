/// Espaçamentos e raios de borda padrão, extraídos do design system
/// (tokens Tailwind `spacing` / `borderRadius` dos protótipos HTML).
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double base = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double gutter = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Margem lateral padrão em telas mobile.
  static const double marginMobile = 16;

  /// Margem lateral padrão em telas desktop.
  static const double marginDesktop = 24;
}

class AppRadius {
  AppRadius._();

  static const double base = 4; // DEFAULT (0.25rem)
  static const double lg = 8; // 0.5rem
  static const double xl = 12; // 0.75rem
  static const double full = 9999;
}

/// Breakpoint único usado em todo o app para alternar entre o layout
/// mobile (bottom navigation) e o layout desktop/tablet (sidebar).
///
/// Mantém o "padrão em todas as telas" pedido: qualquer tela que use
/// [ResponsiveScaffold] respeita automaticamente este valor.
class AppBreakpoints {
  AppBreakpoints._();

  static const double desktop = 900;
}
