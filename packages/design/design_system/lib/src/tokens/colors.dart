import 'package:flutter/material.dart';

/// Цветовые токены-источники. Палитры строит M3 `ColorScheme.fromSeed` —
/// он гарантирует контрастные пары (WCAG); руками цвета в виджетах не задаются.
abstract final class MqColors {
  /// Seed бренда экосистемы (утверждается дизайном Минздрава; смена — правка одной константы).
  static const seed = Color(0xFF1660A8);

  /// Семантика состояний, которой нет в ColorScheme (success/warning) — светлая тема.
  static const successLight = Color(0xFF2E7D32);
  static const onSuccessLight = Color(0xFFFFFFFF);
  static const warningLight = Color(0xFF9A6700);
  static const onWarningLight = Color(0xFFFFFFFF);

  /// Тёмная тема.
  static const successDark = Color(0xFF81C784);
  static const onSuccessDark = Color(0xFF0A2E0C);
  static const warningDark = Color(0xFFF5C518);
  static const onWarningDark = Color(0xFF3A2A00);
}
