part of 'pin_setup_bloc.dart';

/// События мастера — факты прошедшего времени (эталон §12.7).
/// Equatable — для сравнения в тестах (verify по значению).
sealed class PinSetupEvent with Equatable {
  const PinSetupEvent();

  @override
  List<Object?> get props => const [];
}

/// Мастер открыт — узнаём биометрические возможности для последнего шага.
final class PinSetupStarted extends PinSetupEvent {
  const PinSetupStarted();
}

/// Пользователь набрал новый PIN целиком.
final class NewPinEntered extends PinSetupEvent {
  const NewPinEntered({required this.rawPin});

  final String rawPin;

  @override
  List<Object?> get props => [rawPin];

  /// Секрет не печатается (эталон §15).
  @override
  String toString() => 'NewPinEntered(******)';
}

/// Пользователь повторил PIN на шаге подтверждения.
final class ConfirmationEntered extends PinSetupEvent {
  const ConfirmationEntered({required this.rawPin});

  final String rawPin;

  @override
  List<Object?> get props => [rawPin];

  /// Секрет не печатается (эталон §15).
  @override
  String toString() => 'ConfirmationEntered(******)';
}

/// Ответ на предложение включить вход по биометрии.
final class BiometricOfferAnswered extends PinSetupEvent {
  const BiometricOfferAnswered({required this.accepted});

  final bool accepted;

  @override
  List<Object?> get props => [accepted];
}
