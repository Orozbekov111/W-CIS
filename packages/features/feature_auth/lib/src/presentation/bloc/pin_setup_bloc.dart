import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:feature_auth/src/domain/usecases/get_biometric_support.dart';
import 'package:feature_auth/src/domain/usecases/set_biometric_enabled.dart';
import 'package:feature_auth/src/domain/usecases/setup_pin.dart';
import 'package:feature_auth/src/domain/value_objects/pin_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:foundation/foundation.dart';
import 'package:injectable/injectable.dart';

part 'pin_setup_event.dart';
part 'pin_setup_state.dart';

/// Мастер установки PIN: ввод → подтверждение → (опц.) предложение биометрии.
/// Первый ввод хранится в приватном поле блока, НЕ в состоянии: состояния
/// печатаются Bloc-observer-ом, секрет туда не попадает (эталон §15).
@injectable
class PinSetupBloc extends Bloc<PinSetupEvent, PinSetupState> {
  PinSetupBloc(this._setupPin, this._setBiometricEnabled, this._getSupport)
    : super(const PinSetupState()) {
    on<PinSetupStarted>(_onStarted);
    on<NewPinEntered>(_onNewPinEntered, transformer: droppable());
    on<ConfirmationEntered>(_onConfirmationEntered, transformer: droppable());
    on<BiometricOfferAnswered>(_onOfferAnswered, transformer: droppable());
  }

  final SetupPin _setupPin;
  final SetBiometricEnabled _setBiometricEnabled;
  final GetBiometricSupport _getSupport;

  String? _firstPin;

  Future<void> _onStarted(
    PinSetupStarted event,
    Emitter<PinSetupState> emit,
  ) async {
    final support = await _getSupport(const NoParams());
    support.fold((_) {}, (value) => emit(state.copyWith(support: value)));
  }

  Future<void> _onNewPinEntered(
    NewPinEntered event,
    Emitter<PinSetupState> emit,
  ) async {
    // Сброс прошлой ошибки ОТДЕЛЬНЫМ emit: повтор той же ошибки иначе даёт
    // равное состояние, Bloc подавит emit — listener view не очистит буфер,
    // и клавиатура останется заблокированной полным буфером.
    if (state.errorCode != null) emit(state.copyWith(clearError: true));
    // Форма и сила PIN проверяются сразу — до шага подтверждения.
    PinCode.create(event.rawPin).fold(
      (failure) => emit(
        state.copyWith(errorCode: failure is ValidationFailure
            ? failure.code
            : 'generic'),
      ),
      (_) {
        _firstPin = event.rawPin;
        emit(
          state.copyWith(step: PinSetupStep.confirmPin, clearError: true),
        );
      },
    );
  }

  Future<void> _onConfirmationEntered(
    ConfirmationEntered event,
    Emitter<PinSetupState> emit,
  ) async {
    if (event.rawPin != _firstPin) {
      _firstPin = null;
      emit(
        state.copyWith(step: PinSetupStep.enterPin, errorCode: 'pin_mismatch'),
      );
      return;
    }
    emit(state.copyWith(step: PinSetupStep.saving, clearError: true));
    final result = await _setupPin(SetupPinParams(rawPin: event.rawPin));
    _firstPin = null;
    result.fold(
      (_) => emit(
        state.copyWith(step: PinSetupStep.enterPin, errorCode: 'generic'),
      ),
      (_) => emit(
        state.copyWith(
          step: (state.support?.available ?? false)
              ? PinSetupStep.biometricOffer
              : PinSetupStep.done,
        ),
      ),
    );
  }

  Future<void> _onOfferAnswered(
    BiometricOfferAnswered event,
    Emitter<PinSetupState> emit,
  ) async {
    if (event.accepted) {
      final result = await _setBiometricEnabled(
        const SetBiometricEnabledParams(enabled: true),
      );
      // Сбой включения не завершает мастер молча: остаёмся на шаге
      // предложения с ошибкой — пользователь повторит или пропустит.
      if (result.isLeft) {
        emit(state.copyWith(errorCode: 'generic'));
        return;
      }
    }
    emit(state.copyWith(step: PinSetupStep.done, clearError: true));
  }
}
