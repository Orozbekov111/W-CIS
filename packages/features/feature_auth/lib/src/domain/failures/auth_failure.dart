import 'package:foundation/foundation.dart';

/// Доменные отказы локального замка (ADR-013). Sealed — bloc мапит их
/// в состояния исчерпывающим switch (эталон §12.5). Отказы SSO-сессии
/// добавятся отдельной иерархией в срезе гос-SSO.
sealed class LockFailure extends Failure {
  const LockFailure();
}

/// Неверный PIN; [attemptsLeft] — сколько попыток осталось до блокировки.
final class WrongPinFailure extends LockFailure {
  const WrongPinFailure({required this.attemptsLeft});

  final int attemptsLeft;

  @override
  List<Object?> get props => [attemptsLeft];
}

/// Попытки исчерпаны — замок заблокирован до истечения [retryAfter]
/// (прогрессивный локаут, MASTG anti-brute-force).
final class LockedOutFailure extends LockFailure {
  const LockedOutFailure({required this.retryAfter});

  final Duration retryAfter;

  @override
  List<Object?> get props => [retryAfter];
}

/// Операция замка вызвана до установки PIN (разблокировка/включение биометрии).
final class PinNotConfiguredFailure extends LockFailure {
  const PinNotConfiguredFailure();
}

/// Биометрия недоступна: нет сенсора, ничего не зарегистрировано
/// или вход по ней не включён пользователем.
final class BiometricUnavailableFailure extends LockFailure {
  const BiometricUnavailableFailure();
}

/// Пользователь отменил системный диалог биометрии или не был распознан.
/// Не считается неудачной попыткой PIN — счётчики не трогаются.
final class BiometricDismissedFailure extends LockFailure {
  const BiometricDismissedFailure();
}
