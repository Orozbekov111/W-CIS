import 'package:feature_auth/src/domain/repositories/app_lock_repository.dart';
import 'package:feature_auth/src/domain/value_objects/pin_code.dart';
import 'package:foundation/foundation.dart';
import 'package:injectable/injectable.dart';

/// UnlockWithPin: разблокировка замка PIN-ом. Невалидная форма ввода
/// отсекается VO до обращения к хранилищу (и не тратит попытку).
@lazySingleton
class UnlockWithPin implements UseCase<void, UnlockWithPinParams> {
  const UnlockWithPin(this._repository);

  final AppLockRepository _repository;

  @override
  ResultVoid call(UnlockWithPinParams params) =>
      switch (PinCode.create(params.rawPin)) {
        Left(:final value) => Future.value(Left(value)),
        Right(:final value) => _repository.unlockWithPin(value),
      };
}

final class UnlockWithPinParams {
  const UnlockWithPinParams({required this.rawPin});

  final String rawPin;

  /// Секрет не печатается (эталон §15).
  @override
  String toString() => 'UnlockWithPinParams(******)';
}
