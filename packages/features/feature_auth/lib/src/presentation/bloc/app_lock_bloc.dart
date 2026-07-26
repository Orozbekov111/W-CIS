import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:feature_auth/src/domain/failures/auth_failure.dart';
import 'package:feature_auth/src/domain/usecases/get_biometric_support.dart';
import 'package:feature_auth/src/domain/usecases/unlock_with_biometrics.dart';
import 'package:feature_auth/src/domain/usecases/unlock_with_pin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:foundation/foundation.dart';
import 'package:injectable/injectable.dart';

part 'app_lock_event.dart';
part 'app_lock_state.dart';

/// Экран разблокировки: PIN + биометрия. Введённые цифры живут во view
/// (эфемерный буфер) — в блок приходит только целиком собранный ввод,
/// поэтому секрет не попадает в состояния и логи Bloc (эталон §15).
/// Префикс AppLock (не Lock): у Flutter есть свой LockState (shortcuts).
@injectable
class AppLockBloc extends Bloc<AppLockEvent, AppLockState> {
  AppLockBloc(this._unlockWithPin, this._unlockWithBiometrics, this._getSupport)
    : super(const AppLockState()) {
    on<AppLockViewOpened>(_onViewOpened);
    // droppable: пока проверяется первый ввод, повторные отбрасываются
    // (двойной сабмит ≠ две потраченные попытки) — эталон §12.7.
    on<PinSubmitted>(_onPinSubmitted, transformer: droppable());
    on<BiometricPressed>(_onBiometricPressed, transformer: droppable());
  }

  final UnlockWithPin _unlockWithPin;
  final UnlockWithBiometrics _unlockWithBiometrics;
  final GetBiometricSupport _getSupport;

  Future<void> _onViewOpened(
    AppLockViewOpened event,
    Emitter<AppLockState> emit,
  ) async {
    final support = await _getSupport(const NoParams());
    support.fold(
      // Замок обязан работать и без биометрии — отказ не блокирует экран.
      (_) {},
      (value) => emit(state.copyWith(support: value)),
    );
  }

  Future<void> _onPinSubmitted(
    PinSubmitted event,
    Emitter<AppLockState> emit,
  ) async {
    emit(state.copyWith(phase: AppLockPhase.checking, clearFailure: true));
    final result = await _unlockWithPin(
      UnlockWithPinParams(rawPin: event.rawPin),
    );
    emit(result.fold(_toFailureState, (_) => _unlockedState));
  }

  Future<void> _onBiometricPressed(
    BiometricPressed event,
    Emitter<AppLockState> emit,
  ) async {
    emit(state.copyWith(phase: AppLockPhase.checking, clearFailure: true));
    final result = await _unlockWithBiometrics(
      UnlockWithBiometricsParams(localizedReason: event.localizedReason),
    );
    emit(result.fold(_toFailureState, (_) => _unlockedState));
  }

  AppLockState get _unlockedState =>
      state.copyWith(phase: AppLockPhase.unlocked, clearFailure: true);

  AppLockState _toFailureState(Failure failure) => state.copyWith(
    phase: failure is LockedOutFailure
        ? AppLockPhase.lockedOut
        : AppLockPhase.failure,
    failure: failure,
  );
}
