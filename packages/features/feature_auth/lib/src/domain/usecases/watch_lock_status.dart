import 'package:feature_auth/src/domain/entities/lock_status.dart';
import 'package:feature_auth/src/domain/repositories/app_lock_repository.dart';
import 'package:foundation/foundation.dart';
import 'package:injectable/injectable.dart';

/// WatchLockStatus (StreamUseCase): реактивный статус замка — его слушают
/// LockBloc и guard роутера каждого приложения (ADR-013).
@lazySingleton
class WatchLockStatus implements StreamUseCase<LockStatus, NoParams> {
  const WatchLockStatus(this._repository);

  final AppLockRepository _repository;

  @override
  Stream<LockStatus> call(NoParams params) => _repository.watchLockStatus();
}
