import 'package:feature_auth/src/data/mappers/biometric_mapper.dart';
import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';

void main() {
  group('BiometricTypeListMapper', () {
    test('конкретные виды мапятся 1:1', () {
      expect(
        [BiometricType.face, BiometricType.fingerprint, BiometricType.iris]
            .toKinds(),
        {BiometricKind.face, BiometricKind.fingerprint, BiometricKind.iris},
      );
    });

    test('strong/weak (уровни Android без вида) отбрасываются', () {
      expect([BiometricType.strong, BiometricType.weak].toKinds(), isEmpty);
      expect(
        [BiometricType.strong, BiometricType.face].toKinds(),
        {BiometricKind.face},
      );
    });

    test('пустой список → пустое множество', () {
      expect(<BiometricType>[].toKinds(), isEmpty);
    });

    test('дубликаты схлопываются', () {
      expect(
        [BiometricType.face, BiometricType.face].toKinds(),
        hasLength(1),
      );
    });
  });

  group('BiometricSupport.primaryKind', () {
    test('лицо приоритетнее отпечатка (для иконки)', () {
      const support = BiometricSupport(
        available: true,
        enabled: true,
        kinds: {BiometricKind.fingerprint, BiometricKind.face},
      );
      expect(support.primaryKind, BiometricKind.face);
    });

    test('нет видов → null (generic-иконка)', () {
      const support = BiometricSupport(available: true, enabled: true);
      expect(support.primaryKind, isNull);
    });
  });
}
