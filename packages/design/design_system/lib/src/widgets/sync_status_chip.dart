import 'package:design_system/src/theme/app_theme.dart';
import 'package:design_system/src/tokens/radii.dart';
import 'package:design_system/src/tokens/spacing.dart';
import 'package:flutter/material.dart';

/// Визуальный вариант чипа. Маппинг доменного SyncStatus → вариант делает фича:
/// дизайн-система доменных типов не знает (закон пакета).
enum MqChipVariant { success, pending, warning, error }

/// Чип статуса сущности («ожидает отправки», «конфликт»). Текст — из ARB фичи.
class MqSyncStatusChip extends StatelessWidget {
  const MqSyncStatusChip({
    required this.label,
    required this.variant,
    super.key,
  });

  final String label;
  final MqChipVariant variant;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final status = MqStatusColors.of(context);

    final (background, foreground, icon) = switch (variant) {
      MqChipVariant.success => (
        status.success,
        status.onSuccess,
        Icons.check_circle_outline,
      ),
      MqChipVariant.pending => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
        Icons.schedule,
      ),
      MqChipVariant.warning => (
        status.warning,
        status.onWarning,
        Icons.sync_problem,
      ),
      MqChipVariant.error => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.error_outline,
      ),
    };

    // excludeSemantics: иначе label объявляется дважды (узел Semantics +
    // внутренний Text); иконка декоративна и в семантику не попадает.
    return Semantics(
      label: label,
      container: true,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: MqRadii.chip,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MqSpacing.smd,
            vertical: MqSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: MqSpacing.iconSm, color: foreground),
              const SizedBox(width: MqSpacing.xs),
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
