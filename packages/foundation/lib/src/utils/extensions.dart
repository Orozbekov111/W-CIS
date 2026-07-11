// Общие extension-методы. Правило пакета: расширять только вместе с реальным
// потребителем — «на всякий случай» здесь не живёт.

extension StringX on String {
  /// Пустая или из одних пробелов — для валидации форм.
  bool get isBlank => trim().isEmpty;
}

extension DateTimeX on DateTime {
  /// Один календарный день (слоты расписания, группировка визитов).
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;
}
