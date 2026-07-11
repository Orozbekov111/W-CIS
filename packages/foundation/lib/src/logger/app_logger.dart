/// Абстракция логирования (эталон §6.6): пакеты не знают, куда пишется лог.
/// Единственная реализация — core/logging, и только она применяет PII-маскирование.
abstract interface class AppLogger {
  void debug(String message);

  void info(String message);

  void warning(String message, [Object? error, StackTrace? stackTrace]);

  void error(String message, [Object? error, StackTrace? stackTrace]);
}
