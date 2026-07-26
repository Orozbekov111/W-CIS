import 'package:feature_auth/src/data/models/pin_record.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:foundation/foundation.dart';
import 'package:injectable/injectable.dart';

/// Хранение замка в secure storage (Keystore/Keychain — эталон §15 STORAGE).
/// Datasource бросает [StorageException]; Either — уровнем выше (§12.6).
abstract interface class PinLocalDataSource {
  Future<PinRecord?> readPinRecord();
  Future<void> writePinRecord(PinRecord record);
  Future<AttemptsRecord> readAttempts();
  Future<void> writeAttempts(AttemptsRecord record);
  Future<bool> isBiometricEnabled();
  Future<void> setBiometricEnabled({required bool enabled});
}

@LazySingleton(as: PinLocalDataSource)
final class PinLocalDataSourceImpl implements PinLocalDataSource {
  const PinLocalDataSourceImpl(this._storage);

  final FlutterSecureStorage _storage;

  /// Суффикс v1 = версия схемы ключей; миграция — новым ключом, не порчей старого.
  static const _pinKey = 'app_lock_pin_v1';
  static const _attemptsKey = 'app_lock_attempts_v1';
  static const _biometricKey = 'app_lock_biometric_enabled_v1';

  @override
  Future<PinRecord?> readPinRecord() => _guard(() async {
    final raw = await _storage.read(key: _pinKey);
    return raw == null ? null : PinRecord.fromJson(raw);
  });

  @override
  Future<void> writePinRecord(PinRecord record) =>
      _guard(() => _storage.write(key: _pinKey, value: record.toJson()));

  @override
  Future<AttemptsRecord> readAttempts() => _guard(() async {
    final raw = await _storage.read(key: _attemptsKey);
    return raw == null ? AttemptsRecord.clean : AttemptsRecord.fromJson(raw);
  });

  @override
  Future<void> writeAttempts(AttemptsRecord record) =>
      _guard(() => _storage.write(key: _attemptsKey, value: record.toJson()));

  @override
  Future<bool> isBiometricEnabled() =>
      _guard(() async => await _storage.read(key: _biometricKey) == 'true');

  @override
  Future<void> setBiometricEnabled({required bool enabled}) => _guard(
    () => _storage.write(key: _biometricKey, value: enabled.toString()),
  );

  /// Любой сбой платформенного хранилища → [StorageException]:
  /// выше data исключения не летают (эталон §6.3).
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
      // catch без on: битая запись даёт TypeError в fromJson-кастах — это
      // Error, не Exception, и он обязан стать StorageFailure, а не крэшем.
    } catch (e) {
      throw StorageException('secure storage: $e');
    }
  }
}
