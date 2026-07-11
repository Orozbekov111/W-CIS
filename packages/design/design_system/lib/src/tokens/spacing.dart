/// Шкала отступов (кратна 4). Магические числа в вёрстке — reject: только токены.
abstract final class MqSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Минимальная интерактивная цель — требование a11y (WCAG / Material).
  static const double minTapTarget = 48;
}
