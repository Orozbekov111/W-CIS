part of 'app_lock_bloc.dart';

/// Фазы экрана разблокировки.
enum AppLockPhase { initial, checking, failure, lockedOut, unlocked }

/// Один класс состояния (не sealed): биометрическая кнопка, ошибка и ввод
/// сосуществуют на экране одновременно (выбор зафиксирован — эталон §12.7).
/// Введённые цифры сюда не попадают — секрет живёт только во view.
final class AppLockState with Equatable {
  const AppLockState({
    this.phase = AppLockPhase.initial,
    this.support,
    this.failure,
  });

  final AppLockPhase phase;

  /// null — возможности ещё не загружены (кнопку биометрии не показываем).
  final BiometricSupport? support;

  /// Последний отказ — view переводит его в текст исчерпывающим switch.
  final Failure? failure;

  /// Кнопка биометрии видна: пользователь включил её поверх PIN.
  bool get biometricVisible => support?.enabled ?? false;

  AppLockState copyWith({
    AppLockPhase? phase,
    BiometricSupport? support,
    Failure? failure,
    bool clearFailure = false,
  }) => AppLockState(
    phase: phase ?? this.phase,
    support: support ?? this.support,
    failure: clearFailure ? null : (failure ?? this.failure),
  );

  @override
  List<Object?> get props => [phase, support, failure];
}
