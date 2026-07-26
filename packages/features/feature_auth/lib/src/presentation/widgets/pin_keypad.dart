import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Тупая цифровая клавиатура 3×4: цифры, слот под биометрию, backspace.
/// Данные — параметрами, действия — колбэками; о Bloc не знает (эталон §12.7).
/// Кастомная (не системная) осознанно: системная клавиатура кэширует ввод —
/// запрет клавиатурного кэша для секретов (эталон §15 STORAGE).
class PinKeypad extends StatelessWidget {
  const PinKeypad({
    required this.onDigitPressed,
    required this.onBackspacePressed,
    required this.backspaceLabel,
    this.enabled = true,
    this.leading,
    super.key,
  });

  final ValueChanged<int> onDigitPressed;
  final VoidCallback onBackspacePressed;

  /// Подпись backspace для скринридера — текст приходит из ARB (виджет строк не знает).
  final String backspaceLabel;

  /// false — ввод заблокирован (идёт проверка или локаут).
  final bool enabled;

  /// Слот слева от нуля — обычно кнопка биометрии; null — пустое место.
  final Widget? leading;

  /// Тап-цель клавиши: 48dp минимум a11y + запас для основного действия экрана.
  static const double keySize = MqSpacing.minTapTarget + MqSpacing.lg;

  @override
  Widget build(BuildContext context) {
    final rows = <List<Widget>>[
      [for (final d in [1, 2, 3]) _digit(context, d)],
      [for (final d in [4, 5, 6]) _digit(context, d)],
      [for (final d in [7, 8, 9]) _digit(context, d)],
      [
        leading ?? const SizedBox.square(dimension: keySize),
        _digit(context, 0),
        _backspace(context),
      ],
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in rows)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final key in row)
                Padding(
                  padding: const EdgeInsets.all(MqSpacing.xs),
                  child: key,
                ),
            ],
          ),
      ],
    );
  }

  Widget _digit(BuildContext context, int digit) => SizedBox.square(
    dimension: keySize,
    child: OutlinedButton(
      onPressed: enabled ? () => onDigitPressed(digit) : null,
      style: OutlinedButton.styleFrom(
        shape: const CircleBorder(),
        padding: EdgeInsets.zero,
      ),
      child: Text(
        '$digit',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    ),
  );

  Widget _backspace(BuildContext context) => SizedBox.square(
    dimension: keySize,
    child: OutlinedButton(
      onPressed: enabled ? onBackspacePressed : null,
      style: OutlinedButton.styleFrom(
        shape: const CircleBorder(),
        padding: EdgeInsets.zero,
      ),
      child: Semantics(
        label: backspaceLabel,
        child: const Icon(Icons.backspace_outlined),
      ),
    ),
  );
}
