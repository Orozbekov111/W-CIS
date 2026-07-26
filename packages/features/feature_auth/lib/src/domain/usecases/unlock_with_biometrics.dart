import 'package:feature_auth/src/domain/repositories/app_lock_repository.dart';
import 'package:foundation/foundation.dart';
import 'package:injectable/injectable.dart';

/// UnlockWithBiometrics: разблокировка биометрией (Face ID / отпечаток —
/// вид не важен, ADR-013). PIN остаётся обязательным фолбэком.
@lazySingleton
class UnlockWithBiometrics
    implements UseCase<void, UnlockWithBiometricsParams> {
  const UnlockWithBiometrics(this._repository);

  final AppLockRepository _repository;

  @override
  ResultVoid call(UnlockWithBiometricsParams params) =>
      _repository.unlockWithBiometrics(
        localizedReason: params.localizedReason,
      );
}

final class UnlockWithBiometricsParams {
  const UnlockWithBiometricsParams({required this.localizedReason});

  /// Текст системного диалога — из ARB фичи (домен про l10n не знает).
  final String localizedReason;
}
