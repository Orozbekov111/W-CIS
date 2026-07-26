import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:local_auth/local_auth.dart';

/// Итог системного диалога биометрии — плоский результат вместо
/// платформенных исключений (repository мапит его в доменные Failure).
enum BiometricAuthResult { success, dismissed, unavailable }

/// Обёртка local_auth (единственное место знания о нём — закон зоны).
/// Вид биометрии (Face ID / отпечаток) не влияет на логику — только на UI.
abstract interface class BiometricDataSource {
  /// Биометрия пригодна к использованию: сенсор есть И что-то зарегистрировано.
  Future<bool> isAvailable();

  /// Зарегистрированные виды — для иконки/подписи кнопки.
  Future<List<BiometricType>> getAvailableBiometrics();

  /// Системный диалог. `biometricOnly: true` всегда: наш фолбэк — свой PIN,
  /// а не системный код устройства (замок не должен обходиться им).
  Future<BiometricAuthResult> authenticate({required String localizedReason});
}

/// Провайдер плагина: единственная точка его создания — иначе impl
/// не подменить в юнит-тесте (все остальные зависимости среза инжектируются).
@module
abstract class LocalAuthModule {
  @lazySingleton
  LocalAuthentication get localAuth => LocalAuthentication();
}

@LazySingleton(as: BiometricDataSource)
final class BiometricDataSourceImpl implements BiometricDataSource {
  const BiometricDataSourceImpl(this._auth);

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      if (!canCheck) return false;
      final enrolled = await _auth.getAvailableBiometrics();
      return enrolled.isNotEmpty;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } on PlatformException {
      return const [];
    }
  }

  @override
  Future<BiometricAuthResult> authenticate({
    required String localizedReason,
  }) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: localizedReason,
        biometricOnly: true,
      );
      return ok ? BiometricAuthResult.success : BiometricAuthResult.dismissed;
    } on PlatformException {
      // notAvailable · notEnrolled · lockedOut · passcodeNotSet и т.п. —
      // для замка всё едино: биометрией сейчас не войти, PIN остаётся.
      return BiometricAuthResult.unavailable;
    }
  }
}
