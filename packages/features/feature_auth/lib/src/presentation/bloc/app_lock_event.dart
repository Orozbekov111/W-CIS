part of 'app_lock_bloc.dart';

/// События замка — факты прошедшего времени (эталон §12.7).
/// Equatable — для сравнения в тестах (verify по значению).
sealed class AppLockEvent with Equatable {
  const AppLockEvent();

  @override
  List<Object?> get props => const [];
}

/// Экран открыт — пора узнать биометрические возможности устройства.
final class AppLockViewOpened extends AppLockEvent {
  const AppLockViewOpened();
}

/// Пользователь набрал PIN целиком (последняя цифра нажата).
final class PinSubmitted extends AppLockEvent {
  const PinSubmitted({required this.rawPin});

  final String rawPin;

  @override
  List<Object?> get props => [rawPin];

  /// Секрет не печатается — события попадают в лог Bloc-observer (эталон §15).
  @override
  String toString() => 'PinSubmitted(******)';
}

/// Пользователь нажал кнопку биометрии; [localizedReason] — текст
/// системного диалога из ARB фичи (у блока нет доступа к context).
final class BiometricPressed extends AppLockEvent {
  const BiometricPressed({required this.localizedReason});

  final String localizedReason;

  @override
  List<Object?> get props => [localizedReason];
}
