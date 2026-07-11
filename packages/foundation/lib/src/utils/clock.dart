/// Тестируемое время (эталон §6.7): LWW-синк и VO валидируются через Clock.
/// Прямой `DateTime.now()` в зависимых пакетах — reject на ревью.
abstract interface class Clock {
  DateTime now();
}

/// Боевая реализация; в тестах подменяется фиксированным временем.
final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}
