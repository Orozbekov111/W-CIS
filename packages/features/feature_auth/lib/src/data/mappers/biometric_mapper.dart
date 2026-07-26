import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:local_auth/local_auth.dart';

/// Единственное место конверсии платформенных BiometricType → доменные виды
/// (инвариант §4 п.3). strong/weak — уровни защиты Android без конкретного
/// вида: на решение «можно ли биометрией» не влияют (оно по isAvailable),
/// на иконку тоже — отбрасываются (tolerant reader).
extension BiometricTypeListMapper on List<BiometricType> {
  Set<BiometricKind> toKinds() => {
    for (final type in this) ?_kindOf(type),
  };
}

BiometricKind? _kindOf(BiometricType type) => switch (type) {
  BiometricType.face => BiometricKind.face,
  BiometricType.fingerprint => BiometricKind.fingerprint,
  BiometricType.iris => BiometricKind.iris,
  BiometricType.strong || BiometricType.weak => null,
};
