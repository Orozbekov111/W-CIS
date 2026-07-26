import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:feature_auth/src/domain/entities/lock_status.dart';
import 'package:feature_auth/src/domain/value_objects/pin_code.dart';
import 'package:foundation/foundation.dart';

/// Контракт локального замка (ADR-013) — точка Dependency Inversion.
/// Замок полностью локален: бэкенд не участвует, offline-модель не затронута.
/// Хранение верификатора, KDF, анти-brute-force — забота реализации (data).
abstract interface class AppLockRepository {
  /// Реактивный статус замка. Первый элемент — текущее состояние;
  /// guard роутера приложения слушает этот стрим (reevaluateListenable).
  Stream<LockStatus> watchLockStatus();

  /// Установка (или смена при уже открытом замке) PIN.
  /// Успех переводит замок в [LockStatus.unlocked].
  ResultVoid setupPin(PinCode pin);

  /// Разблокировка PIN-ом. Отказы: `WrongPinFailure` · `LockedOutFailure`
  /// · `PinNotConfiguredFailure` (см. failures/auth_failure.dart).
  ResultVoid unlockWithPin(PinCode pin);

  /// Разблокировка биометрией ([localizedReason] — текст системного диалога,
  /// приходит из l10n presentation). Отказы: `BiometricUnavailableFailure`
  /// · `BiometricDismissedFailure` · `PinNotConfiguredFailure`.
  ResultVoid unlockWithBiometrics({required String localizedReason});

  /// Возможности устройства + включена ли биометрия пользователем.
  ResultFuture<BiometricSupport> getBiometricSupport();

  /// Включить/выключить вход по биометрии (opt-in поверх PIN).
  ResultVoid setBiometricEnabled({required bool enabled});

  /// Запереть приложение (уход в фон / тайм-аут неактивности — wiring apps).
  ResultVoid lock();
}
