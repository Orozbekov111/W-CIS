part of 'pin_setup_bloc.dart';

/// Шаги мастера установки PIN.
enum PinSetupStep { enterPin, confirmPin, saving, biometricOffer, done }

/// Один класс состояния (не sealed): ошибка валидации сосуществует
/// с текущим шагом (выбор зафиксирован — эталон §12.7). Секретов не хранит.
final class PinSetupState with Equatable {
  const PinSetupState({
    this.step = PinSetupStep.enterPin,
    this.errorCode,
    this.support,
  });

  final PinSetupStep step;

  /// Машиночитаемый код ошибки: `pin_format` · `pin_trivial` · `pin_mismatch`
  /// · `generic`; view переводит его в текст ARB (никаких строк из блока).
  final String? errorCode;

  /// null — возможности ещё не загружены.
  final BiometricSupport? support;

  PinSetupState copyWith({
    PinSetupStep? step,
    String? errorCode,
    BiometricSupport? support,
    bool clearError = false,
  }) => PinSetupState(
    step: step ?? this.step,
    errorCode: clearError ? null : (errorCode ?? this.errorCode),
    support: support ?? this.support,
  );

  @override
  List<Object?> get props => [step, errorCode, support];
}
