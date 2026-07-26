import 'dart:typed_data';

import 'package:feature_auth/src/data/models/pin_record.dart';
import 'package:test/test.dart';

void main() {
  group('PinRecord', () {
    test('json round-trip сохраняет все поля', () {
      final record = PinRecord(
        salt: Uint8List.fromList(List.generate(32, (i) => i)),
        verifier: Uint8List.fromList(List.generate(32, (i) => 255 - i)),
        iterations: 150000,
      );

      final restored = PinRecord.fromJson(record.toJson());

      expect(restored.salt, record.salt);
      expect(restored.verifier, record.verifier);
      expect(restored.iterations, 150000);
      expect(restored.version, PinRecord.currentVersion);
    });
  });

  group('AttemptsRecord', () {
    test('round-trip с локаутом (UTC)', () {
      final until = DateTime.utc(2026, 7, 13, 12, 30);
      final record = AttemptsRecord(failedCount: 6, lockUntil: until);

      final restored = AttemptsRecord.fromJson(record.toJson());

      expect(restored.failedCount, 6);
      expect(restored.lockUntil, until);
    });

    test('round-trip без локаута (null)', () {
      final restored =
          AttemptsRecord.fromJson(AttemptsRecord.clean.toJson());
      expect(restored.failedCount, 0);
      expect(restored.lockUntil, isNull);
    });
  });
}
