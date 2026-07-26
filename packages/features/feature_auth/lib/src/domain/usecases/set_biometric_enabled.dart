import 'package:feature_auth/src/domain/repositories/app_lock_repository.dart';
import 'package:foundation/foundation.dart';
import 'package:injectable/injectable.dart';

/// SetBiometricEnabled: включить/выключить вход по биометрии.
/// Политика «биометрия — только поверх установленного PIN» — в репозитории.
@lazySingleton
class SetBiometricEnabled
    implements UseCase<void, SetBiometricEnabledParams> {
  const SetBiometricEnabled(this._repository);

  final AppLockRepository _repository;

  @override
  ResultVoid call(SetBiometricEnabledParams params) =>
      _repository.setBiometricEnabled(enabled: params.enabled);
}

final class SetBiometricEnabledParams {
  const SetBiometricEnabledParams({required this.enabled});

  final bool enabled;
}
