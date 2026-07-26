import 'package:feature_auth/src/domain/repositories/app_lock_repository.dart';
import 'package:foundation/foundation.dart';
import 'package:injectable/injectable.dart';

/// LockApp: запереть приложение. Вызывается wiring-ом приложения при уходе
/// в фон / тайм-ауте неактивности (политика — здесь, таймер — деталь apps).
@lazySingleton
class LockApp implements UseCase<void, NoParams> {
  const LockApp(this._repository);

  final AppLockRepository _repository;

  @override
  ResultVoid call(NoParams params) => _repository.lock();
}
