import 'package:design_system/src/tokens/spacing.dart';
import 'package:design_system/src/widgets/mq_button.dart';
import 'package:flutter/material.dart';

/// Три состояния экрана (Loading · Error · Empty) — единый вид во всех приложениях.
/// Тексты приходят снаружи: виджеты не знают ни локали, ни Failure.
class MqLoadingView extends StatelessWidget {
  const MqLoadingView({this.semanticLabel, super.key});

  /// Что озвучить скринридеру («Загрузка списка записей»).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(semanticsLabel: semanticLabel),
    );
  }
}

class MqErrorView extends StatelessWidget {
  const MqErrorView({
    required this.message,
    this.retryLabel,
    this.onRetry,
    super.key,
  });

  final String message;

  /// Пара retryLabel+onRetry показывает кнопку повтора.
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(MqSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 40, color: scheme.error),
            const SizedBox(height: MqSpacing.sm),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null && retryLabel != null) ...[
              const SizedBox(height: MqSpacing.md),
              MqButton(label: retryLabel!, onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}

class MqEmptyView extends StatelessWidget {
  const MqEmptyView({
    required this.message,
    this.icon = Icons.inbox_outlined,
    super.key,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(MqSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: scheme.outline),
            const SizedBox(height: MqSpacing.sm),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
