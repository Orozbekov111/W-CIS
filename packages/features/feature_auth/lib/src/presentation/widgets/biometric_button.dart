import 'package:design_system/design_system.dart';
import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:flutter/material.dart';

/// Тупая кнопка биометрии: иконка по виду сенсора, подпись — параметром
/// (из ARB вызывающего view). О local_auth и Bloc не знает (закон зоны).
class BiometricButton extends StatelessWidget {
  const BiometricButton({
    required this.label,
    required this.onPressed,
    this.kind,
    super.key,
  });

  /// Подпись для скринридера и тултипа — из ARB.
  final String label;

  final VoidCallback? onPressed;

  /// Вид биометрии — только выбор иконки; null — generic-иконка.
  final BiometricKind? kind;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: MqSpacing.minTapTarget + MqSpacing.lg,
      child: IconButton(
        onPressed: onPressed,
        tooltip: label,
        iconSize: MqSpacing.xl,
        icon: Icon(switch (kind) {
          BiometricKind.face => Icons.face,
          BiometricKind.fingerprint => Icons.fingerprint,
          BiometricKind.iris => Icons.visibility,
          null => Icons.lock_open,
        }),
      ),
    );
  }
}
