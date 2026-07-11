import 'package:design_system/src/tokens/spacing.dart';
import 'package:flutter/material.dart';

/// Баннер «работаем офлайн» (стратегии чтения §13.2: кэш честно помечается).
/// Показ/скрытие решает app-shell по connectivity; текст приходит из ARB.
class MqOfflineBanner extends StatelessWidget {
  const MqOfflineBanner({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MqSpacing.md,
            vertical: MqSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(Icons.cloud_off, size: 18, color: scheme.onSurfaceVariant),
              const SizedBox(width: MqSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
