import 'dart:convert';
import 'dart:typed_data';

/// Формат хранения верификатора PIN в secure storage (ADR-013).
///
/// Не Freezed осознанно: инвариант «DTO — Freezed» относится к серверным
/// контрактам (появятся в срезе SSO); это внутренний формат устройства —
/// ручной JSON в ~30 строк без кодогенерации, покрыт тестом маппинга.
final class PinRecord {
  const PinRecord({
    required this.salt,
    required this.verifier,
    required this.iterations,
    // Дефолт — только для записи НОВЫХ записей; fromJson читает поле строго:
    // запись без version — битая, а не «старая» (v1 — первая версия схемы).
    this.version = currentVersion,
  });

  factory PinRecord.fromJson(String source) {
    final map = jsonDecode(source) as Map<String, dynamic>;
    return PinRecord(
      salt: base64Decode(map['salt'] as String),
      verifier: base64Decode(map['verifier'] as String),
      iterations: map['iterations'] as int,
      version: map['version'] as int,
    );
  }

  /// Версия схемы верификатора — для будущей миграции параметров KDF.
  static const int currentVersion = 1;

  final Uint8List salt;
  final Uint8List verifier;
  final int iterations;
  final int version;

  String toJson() => jsonEncode({
    'salt': base64Encode(salt),
    'verifier': base64Encode(verifier),
    'iterations': iterations,
    'version': version,
  });
}

/// Счётчики анти-brute-force (MASTG): неудачные попытки + время локаута.
final class AttemptsRecord {
  const AttemptsRecord({required this.failedCount, this.lockUntil});

  factory AttemptsRecord.fromJson(String source) {
    final map = jsonDecode(source) as Map<String, dynamic>;
    final lockUntilMillis = map['lockUntil'] as int?;
    return AttemptsRecord(
      failedCount: map['failedCount'] as int,
      lockUntil: lockUntilMillis == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(lockUntilMillis, isUtc: true),
    );
  }

  static const AttemptsRecord clean = AttemptsRecord(failedCount: 0);

  final int failedCount;

  /// До этого момента (UTC) разблокировка PIN-ом запрещена; null — нет локаута.
  final DateTime? lockUntil;

  String toJson() => jsonEncode({
    'failedCount': failedCount,
    'lockUntil': lockUntil?.millisecondsSinceEpoch,
  });
}
