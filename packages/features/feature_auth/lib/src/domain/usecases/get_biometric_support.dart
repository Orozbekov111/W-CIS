import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:feature_auth/src/domain/repositories/app_lock_repository.dart';
import 'package:foundation/foundation.dart';
import 'package:injectable/injectable.dart';

/// GetBiometricSupport: что умеет устройство (Face ID / отпечаток / ничего)
/// и включил ли пользователь вход по биометрии. UI строит кнопки по этому
/// снимку, а не по догадкам о платформе (ADR-013).
@lazySingleton
class GetBiometricSupport implements UseCase<BiometricSupport, NoParams> {
  const GetBiometricSupport(this._repository);

  final AppLockRepository _repository;

  @override
  ResultFuture<BiometricSupport> call(NoParams params) =>
      _repository.getBiometricSupport();
}
