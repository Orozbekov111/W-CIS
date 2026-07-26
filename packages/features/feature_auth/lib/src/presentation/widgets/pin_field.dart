import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Тупой индикатор ввода PIN: точки заполняются по мере набора.
/// Исключён из семантики целиком — скринридер не зачитывает ни количество
/// введённых цифр, ни сами цифры (закон зоны, MASVS-AUTH). Прогресс ввода
/// незрячий пользователь получает от клавиатуры, а не от секрета.
class PinField extends StatelessWidget {
  const PinField({
    required this.length,
    required this.filled,
    this.error = false,
    super.key,
  });

  /// Полная длина PIN (количество точек).
  final int length;

  /// Сколько цифр уже введено.
  final int filled;

  /// Подсветить ошибку (неверный PIN / не совпало подтверждение).
  final bool error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = error ? scheme.error : scheme.primary;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: MqSpacing.sm),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: MqSpacing.md,
                height: MqSpacing.md,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < filled ? color : Colors.transparent,
                  border: Border.all(color: color, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
