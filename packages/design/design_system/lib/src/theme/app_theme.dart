import 'package:design_system/src/tokens/colors.dart';
import 'package:design_system/src/tokens/radii.dart';
import 'package:design_system/src/tokens/spacing.dart';
import 'package:design_system/src/tokens/typography.dart';
import 'package:flutter/material.dart';

/// Семантические цвета состояний, которых нет в ColorScheme (ThemeExtension —
/// официальный механизм кастомных токенов). Виджеты читают через `MqStatusColors.of(context)`.
@immutable
class MqStatusColors extends ThemeExtension<MqStatusColors> {
  const MqStatusColors({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
  });

  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;

  static const light = MqStatusColors(
    success: MqColors.successLight,
    onSuccess: MqColors.onSuccessLight,
    warning: MqColors.warningLight,
    onWarning: MqColors.onWarningLight,
  );

  static const dark = MqStatusColors(
    success: MqColors.successDark,
    onSuccess: MqColors.onSuccessDark,
    warning: MqColors.warningDark,
    onWarning: MqColors.onWarningDark,
  );

  static MqStatusColors of(BuildContext context) =>
      Theme.of(context).extension<MqStatusColors>() ?? light;

  @override
  MqStatusColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
  }) => MqStatusColors(
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
    warning: warning ?? this.warning,
    onWarning: onWarning ?? this.onWarning,
  );

  @override
  MqStatusColors lerp(MqStatusColors? other, double t) => other == null
      ? this
      : MqStatusColors(
          success: Color.lerp(success, other.success, t)!,
          onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
          onWarning: Color.lerp(onWarning, other.onWarning, t)!,
        );
}

/// Единая тема всех приложений экосистемы: light/dark + high-contrast варианты
/// (contrastLevel — штатная ручка fromSeed). Приложения ничего не переопределяют.
abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  /// Для системной настройки «высокий контраст» (MediaQuery.highContrast).
  static ThemeData lightHighContrast() =>
      _build(Brightness.light, contrastLevel: 1);

  static ThemeData darkHighContrast() =>
      _build(Brightness.dark, contrastLevel: 1);

  static ThemeData _build(Brightness brightness, {double contrastLevel = 0}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: MqColors.seed,
      brightness: brightness,
      contrastLevel: contrastLevel,
    );
    final isDark = brightness == Brightness.dark;

    return ThemeData(
      colorScheme: scheme,
      textTheme: MqTypography.resolve(),
      extensions: [if (isDark) MqStatusColors.dark else MqStatusColors.light],
      // Тап-цель ≥ 48dp зашита в тему: фичи получают a11y бесплатно (эталон §19).
      materialTapTargetSize: MaterialTapTargetSize.padded,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(
            MqSpacing.minTapTarget,
            MqSpacing.minTapTarget,
          ),
          shape: const RoundedRectangleBorder(borderRadius: MqRadii.field),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: MqRadii.field),
        contentPadding: EdgeInsets.symmetric(
          horizontal: MqSpacing.md,
          vertical: MqSpacing.sm + MqSpacing.xs,
        ),
      ),
      cardTheme: const CardThemeData(
        shape: RoundedRectangleBorder(borderRadius: MqRadii.card),
      ),
    );
  }
}
