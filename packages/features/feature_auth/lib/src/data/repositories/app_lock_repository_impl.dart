import 'dart:async';
import 'dart:math';

import 'package:feature_auth/src/data/datasources/local/biometric_data_source.dart';
import 'package:feature_auth/src/data/datasources/local/pin_hasher.dart';
import 'package:feature_auth/src/data/datasources/local/pin_local_data_source.dart';
import 'package:feature_auth/src/data/mappers/biometric_mapper.dart';
import 'package:feature_auth/src/data/models/pin_record.dart';
import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:feature_auth/src/domain/entities/lock_status.dart';
import 'package:feature_auth/src/domain/failures/auth_failure.dart';
import 'package:feature_auth/src/domain/repositories/app_lock_repository.dart';
import 'package:feature_auth/src/domain/value_objects/pin_code.dart';
import 'package:foundation/foundation.dart';
import 'package:injectable/injectable.dart';

/// Реализация замка — единственный владелец его политики (ADR-013):
/// верификатор PBKDF2 в secure storage, прогрессивный локаут (MASTG),
/// биометрия строго поверх установленного PIN. Полностью офлайн.
@LazySingleton(as: AppLockRepository, env: [Environment.prod, 'staging'])
final class AppLockRepositoryImpl implements AppLockRepository {
  AppLockRepositoryImpl(this._pins, this._biometrics, this._hasher, this._clock);

  final PinLocalDataSource _pins;
  final BiometricDataSource _biometrics;
  final PinHasher _hasher;
  final Clock _clock;

  /// Анти-brute-force: после [_maxAttempts] неудач — локаут [_baseLockout],
  /// каждая следующая неудача удваивает его (потолок [_maxLockout]).
  static const int _maxAttempts = 5;
  static const Duration _baseLockout = Duration(seconds: 30);
  static const Duration _maxLockout = Duration(minutes: 30);

  final _statusController = StreamController<LockStatus>.broadcast();
  LockStatus? _status;

  @override
  Stream<LockStatus> watchLockStatus() async* {
    // Подписка ДО вычисления начального статуса: переход, случившийся во
    // время await (broadcast не буферизует), не должен потеряться guard-ом.
    final pending = StreamController<LockStatus>();
    final subscription = _statusController.stream.listen(
      pending.add,
      onError: pending.addError,
      onDone: pending.close,
    );
    try {
      yield await _currentStatus();
      yield* pending.stream;
    } finally {
      await subscription.cancel();
      // close без await: у pending может не быть слушателя (отмена до yield*),
      // а close такого контроллера завершается только после доставки done.
      unawaited(pending.close());
    }
  }

  @override
  ResultVoid setupPin(PinCode pin) => _guard(() async {
    // Смена PIN на запертом замке запрещена: сначала разблокировка.
    if (await _currentStatus() == LockStatus.locked) {
      return const Left(PermissionFailure());
    }
    final salt = _hasher.generateSalt();
    final verifier = await _hasher.derive(pin: pin.value, salt: salt);
    await _pins.writePinRecord(
      PinRecord(
        salt: salt,
        verifier: verifier,
        iterations: PinHasher.iterations,
      ),
    );
    await _pins.writeAttempts(AttemptsRecord.clean);
    _emit(LockStatus.unlocked);
    return const Right(null);
  });

  @override
  ResultVoid unlockWithPin(PinCode pin) => _guard(() async {
    final record = await _pins.readPinRecord();
    if (record == null) return const Left(PinNotConfiguredFailure());

    final attempts = await _pins.readAttempts();
    final now = _clock.now().toUtc();
    final lockUntil = attempts.lockUntil;
    if (lockUntil != null && lockUntil.isAfter(now)) {
      return Left(LockedOutFailure(retryAfter: lockUntil.difference(now)));
    }

    final derived = await _hasher.derive(
      pin: pin.value,
      salt: record.salt,
      iterations: record.iterations,
    );
    if (_hasher.constantTimeEquals(derived, record.verifier)) {
      await _pins.writeAttempts(AttemptsRecord.clean);
      _emit(LockStatus.unlocked);
      return const Right(null);
    }
    return Left(await _registerFailedAttempt(attempts, now));
  });

  @override
  ResultVoid unlockWithBiometrics({required String localizedReason}) =>
      _guard(() async {
        if (await _pins.readPinRecord() == null) {
          return const Left(PinNotConfiguredFailure());
        }
        if (!await _pins.isBiometricEnabled()) {
          return const Left(BiometricUnavailableFailure());
        }
        final result = await _biometrics.authenticate(
          localizedReason: localizedReason,
        );
        switch (result) {
          case BiometricAuthResult.success:
            _emit(LockStatus.unlocked);
            return const Right(null);
          case BiometricAuthResult.dismissed:
            return const Left(BiometricDismissedFailure());
          case BiometricAuthResult.unavailable:
            return const Left(BiometricUnavailableFailure());
        }
      });

  @override
  ResultFuture<BiometricSupport> getBiometricSupport() => _guard(() async {
    final available = await _biometrics.isAvailable();
    final kinds = available
        ? (await _biometrics.getAvailableBiometrics()).toKinds()
        : <BiometricKind>{};
    final enabled = available && await _pins.isBiometricEnabled();
    return Right(
      BiometricSupport(available: available, enabled: enabled, kinds: kinds),
    );
  });

  @override
  ResultVoid setBiometricEnabled({required bool enabled}) => _guard(() async {
    if (enabled) {
      if (await _pins.readPinRecord() == null) {
        return const Left(PinNotConfiguredFailure());
      }
      if (!await _biometrics.isAvailable()) {
        return const Left(BiometricUnavailableFailure());
      }
    }
    await _pins.setBiometricEnabled(enabled: enabled);
    return const Right(null);
  });

  @override
  ResultVoid lock() => _guard(() async {
    if (await _pins.readPinRecord() != null) _emit(LockStatus.locked);
    return const Right(null);
  });

  @disposeMethod
  Future<void> dispose() => _statusController.close();

  /// Неудачная попытка: инкремент счётчика; с порога — прогрессивный локаут.
  /// Конкурентного инкремента нет по построению: submit в bloc — droppable.
  Future<LockFailure> _registerFailedAttempt(
    AttemptsRecord attempts,
    DateTime now,
  ) async {
    final failed = attempts.failedCount + 1;
    if (failed < _maxAttempts) {
      await _pins.writeAttempts(AttemptsRecord(failedCount: failed));
      return WrongPinFailure(attemptsLeft: _maxAttempts - failed);
    }
    final overflow = failed - _maxAttempts;
    final lockout = _baseLockout * pow(2, min(overflow, 10)).toInt();
    final effective = lockout > _maxLockout ? _maxLockout : lockout;
    await _pins.writeAttempts(
      AttemptsRecord(failedCount: failed, lockUntil: now.add(effective)),
    );
    return LockedOutFailure(retryAfter: effective);
  }

  Future<LockStatus> _currentStatus() async {
    final cached = _status;
    if (cached != null) return cached;
    final configured = await _pins.readPinRecord() != null;
    // ??= с перечитыванием ПОСЛЕ await: параллельный _emit во время чтения
    // хранилища не должен быть перезатёрт устаревшим значением.
    return _status ??= configured ? LockStatus.locked : LockStatus.notConfigured;
  }

  void _emit(LockStatus status) {
    if (_status == status) return;
    _status = status;
    _statusController.add(status);
  }

  /// Единая рамка: datasource-исключения → Failure (эталон §12.6).
  Future<Either<Failure, T>> _guard<T>(
    Future<Either<Failure, T>> Function() action,
  ) async {
    try {
      return await action();
    } on AppException catch (e) {
      return Left(e.toFailure());
    }
  }
}
