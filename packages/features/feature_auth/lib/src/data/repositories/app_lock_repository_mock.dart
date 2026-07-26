import 'dart:async';

import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:feature_auth/src/domain/entities/lock_status.dart';
import 'package:feature_auth/src/domain/failures/auth_failure.dart';
import 'package:feature_auth/src/domain/repositories/app_lock_repository.dart';
import 'package:feature_auth/src/domain/value_objects/pin_code.dart';
import 'package:foundation/foundation.dart';
import 'package:injectable/injectable.dart';

/// Тот же контракт на фикстурах (эталон §12.6): dev-окружение DI, демо
/// без secure storage/сенсоров, быстрые widget-тесты. PIN живёт в памяти.
@LazySingleton(as: AppLockRepository, env: [Environment.dev])
final class AppLockRepositoryMock implements AppLockRepository {
  final _statusController = StreamController<LockStatus>.broadcast();
  LockStatus _status = LockStatus.notConfigured;
  String? _pin;
  bool _biometricEnabled = false;

  @override
  Stream<LockStatus> watchLockStatus() async* {
    // Тот же порядок «подписка → начальный статус», что в impl: переход
    // между первым yield и подпиской не теряется.
    final pending = StreamController<LockStatus>();
    final subscription = _statusController.stream.listen(
      pending.add,
      onError: pending.addError,
      onDone: pending.close,
    );
    try {
      yield _status;
      yield* pending.stream;
    } finally {
      await subscription.cancel();
      // close без await: у pending может не быть слушателя (отмена до yield*),
      // а close такого контроллера завершается только после доставки done.
      unawaited(pending.close());
    }
  }

  @override
  ResultVoid setupPin(PinCode pin) async {
    if (_status == LockStatus.locked) return const Left(PermissionFailure());
    _pin = pin.value;
    _emit(LockStatus.unlocked);
    return const Right(null);
  }

  @override
  ResultVoid unlockWithPin(PinCode pin) async {
    if (_pin == null) return const Left(PinNotConfiguredFailure());
    if (pin.value != _pin) {
      return const Left(WrongPinFailure(attemptsLeft: 4));
    }
    _emit(LockStatus.unlocked);
    return const Right(null);
  }

  @override
  ResultVoid unlockWithBiometrics({required String localizedReason}) async {
    if (_pin == null) return const Left(PinNotConfiguredFailure());
    if (!_biometricEnabled) return const Left(BiometricUnavailableFailure());
    _emit(LockStatus.unlocked);
    return const Right(null);
  }

  @override
  ResultFuture<BiometricSupport> getBiometricSupport() async => Right(
    BiometricSupport(
      available: true,
      enabled: _biometricEnabled,
      kinds: const {BiometricKind.face},
    ),
  );

  @override
  ResultVoid setBiometricEnabled({required bool enabled}) async {
    if (enabled && _pin == null) return const Left(PinNotConfiguredFailure());
    _biometricEnabled = enabled;
    return const Right(null);
  }

  @override
  ResultVoid lock() async {
    if (_pin != null) _emit(LockStatus.locked);
    return const Right(null);
  }

  @disposeMethod
  Future<void> dispose() => _statusController.close();

  void _emit(LockStatus status) {
    if (_status == status) return;
    _status = status;
    _statusController.add(status);
  }
}
