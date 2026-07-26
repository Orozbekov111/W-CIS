import 'package:feature_auth/src/domain/repositories/app_lock_repository.dart';
import 'package:feature_auth/src/domain/value_objects/pin_code.dart';
import 'package:foundation/foundation.dart';
import 'package:injectable/injectable.dart';

/// SetupPin: валидация VO + установка PIN-замка. Принимает сырой ввод —
/// правило «что такое валидный PIN» живёт в VO, не размазано по блокам.
@lazySingleton
class SetupPin implements UseCase<void, SetupPinParams> {
  const SetupPin(this._repository);

  final AppLockRepository _repository;

  @override
  ResultVoid call(SetupPinParams params) =>
      switch (PinCode.create(params.rawPin)) {
        Left(:final value) => Future.value(Left(value)),
        Right(:final value) => _repository.setupPin(value),
      };
}

final class SetupPinParams {
  const SetupPinParams({required this.rawPin});

  final String rawPin;

  /// Секрет не печатается (эталон §15).
  @override
  String toString() => 'SetupPinParams(******)';
}
