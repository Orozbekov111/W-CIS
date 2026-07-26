import 'package:talker_flutter/talker_flutter.dart';

/// Единая палитра консольных логов (xterm-256). Держим ВСЕ цвета в одном месте
/// — чтобы «цвет = смысл» ревьюился одной таблицей (эталон §16, ADR-012).
///
/// | Категория        | xterm | Цвет     |
/// |------------------|-------|----------|
/// | success          | 46    | зелёный  |
/// | bloc: событие    | 51    | голубой  |
/// | bloc: переход    | 207   | розовый  |
///
/// Стандартные уровни (debug/info/warning/error) красит сам Talker дефолтными
/// перьями — свои типы нужны только там, где уровня-синонима нет.
abstract final class LogPalette {
  static const success = 46;
  static const blocEvent = 51;
  static const blocTransition = 207;
}

/// Успех операции — отдельный ЗЕЛЁНЫЙ тип. В отчёте-первоисточнике это
/// помечено как пробел: success нельзя маппить на info — визуально не отличить.
final class SuccessLog extends TalkerLog {
  SuccessLog(super.message);

  @override
  AnsiPen get pen => AnsiPen()..xterm(LogPalette.success);

  @override
  String get title => 'success';
}

/// Входящее событие Bloc (голубой). Пишет `AppBlocObserver`.
final class BlocEventLog extends TalkerLog {
  BlocEventLog(super.message);

  @override
  AnsiPen get pen => AnsiPen()..xterm(LogPalette.blocEvent);

  // Разные title: в истории/на TalkerScreen цвет не виден — типы различимы текстом.
  @override
  String get title => 'bloc-event';
}

/// Переход состояния Bloc/Cubit (розовый). Пишет `AppBlocObserver`.
final class BlocTransitionLog extends TalkerLog {
  BlocTransitionLog(super.message);

  @override
  AnsiPen get pen => AnsiPen()..xterm(LogPalette.blocTransition);

  @override
  String get title => 'bloc-transition';
}
