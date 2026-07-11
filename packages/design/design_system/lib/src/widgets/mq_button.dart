import 'package:design_system/src/tokens/spacing.dart';
import 'package:flutter/material.dart';

/// Основная кнопка экосистемы: тап-цель ≥ 48dp (из темы), встроенный
/// индикатор загрузки, Semantics по умолчанию. Текст приходит снаружи (из ARB).
class MqButton extends StatelessWidget {
  const MqButton({
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    super.key,
  });

  final String label;

  /// null — кнопка выключена (и озвучивается скринридером как выключенная).
  final VoidCallback? onPressed;

  /// true — показывает индикатор и блокирует нажатия (двойной тап ≠ два действия).
  final bool loading;

  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final child = loading
        ? SizedBox.square(
            dimension: MqSpacing.lg,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          )
        : Text(label);
    final effectiveOnPressed = loading ? null : onPressed;

    // Без иконки — обычный вариант: .icon даже с пустым слотом добавляет gap.
    if (icon == null || loading) {
      return FilledButton(onPressed: effectiveOnPressed, child: child);
    }
    return FilledButton.icon(
      onPressed: effectiveOnPressed,
      icon: Icon(icon),
      label: child,
    );
  }
}
