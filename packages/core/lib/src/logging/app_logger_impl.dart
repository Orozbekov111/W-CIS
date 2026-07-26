import 'dart:developer' as developer;

import 'package:core/src/logging/app_logs.dart';
import 'package:core/src/logging/talker_factory.dart';
import 'package:foundation/foundation.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Реализация [AppLogger] на Talker (ADR-012) — ЕДИНСТВЕННОЕ место, где
/// применяется PII/PHI-маскирование (§15, MASVS-STORAGE) ДО записи в лог.
///
/// Поведение по окружениям:
///  • dev/staging — цветной вывод и история через Talker (красиво и читаемо);
///  • prod        — Talker выключен; наружу идут только warning+ в системный
///    лог (`dart:developer`), без тел и без PHI. debug/info в prod не
///    существуют вовсе — самые шумные категории не пишутся даже в системный лог.
///
/// Инвариант §4 п.3 (граница слоёв = типы): тип [Talker] НЕ протекает через
/// интерфейс [AppLogger]. Наружу для прикладного кода — только 4 метода
/// интерфейса. Сам [talker] доступен ЛИШЬ composition-root'у приложения
/// (BlocObserver, route-observer, dev-экран журнала) — они живут в core/app,
/// граница ярусов не пересекается.
final class TalkerAppLogger implements AppLogger {
  TalkerAppLogger({required Env env})
    : _verbose = !env.isProd,
      talker = TalkerFactory.create(env);

  /// Корневой Talker. Только для сборки в app/ (observer, route-observer,
  /// dev-экран). Прикладной код и фичи логируют через интерфейс [AppLogger].
  final Talker talker;

  final bool _verbose;

  /// true в dev/staging. Используется сборкой app/ для условного включения
  /// route-observer и dev-экрана логов (в prod их нет).
  bool get isVerbose => _verbose;

  // Маскирование PHI/PII в свободном тексте — best-effort по известным
  // форматам; телефоны: +996 и локальный 0XXXXXXXXX, с пробелами/дефисами.
  static final _inn = RegExp(r'\b[12]\d{13}\b');
  static final _phone = RegExp(r'(?:\+996|\b0)[\s-]?\d(?:[\s-]?\d){8}');
  static final _email = RegExp(r'[\w.+-]+@[\w-]+\.[\w.-]+');

  /// Маскирует ИНН/телефон/email в свободном тексте. Публична для других
  /// писателей core (например `AppBlocObserver`) — маскирование обязано
  /// произойти ДО записи в лог в ЛЮБОМ канале (закон зоны, §4.7).
  static String mask(String message) => message
      .replaceAll(_inn, '⟨ИНН⟩')
      .replaceAll(_phone, '⟨телефон⟩')
      .replaceAll(_email, '⟨email⟩');

  // Произвольные исключения (FlutterError, FormatException с фрагментом
  // ответа сервера) могут нести PHI в тексте — в лог идёт тип + маскированная
  // строка, сам объект не передаётся ни в Talker, ни в developer.log.
  static Object? _maskError(Object? error) =>
      error == null ? null : '${error.runtimeType}: ${mask('$error')}';

  @override
  void debug(String message) {
    if (_verbose) talker.debug(mask(message));
  }

  @override
  void info(String message) {
    if (_verbose) talker.info(mask(message));
  }

  @override
  void warning(String message, [Object? error, StackTrace? stackTrace]) {
    final masked = mask(message);
    if (_verbose) {
      talker.warning(masked, _maskError(error), stackTrace);
    } else {
      developer.log(
        masked,
        level: 900,
        error: _maskError(error),
        stackTrace: stackTrace,
      );
    }
  }

  @override
  void error(String message, [Object? error, StackTrace? stackTrace]) {
    final masked = mask(message);
    if (_verbose) {
      talker.error(masked, _maskError(error), stackTrace);
    } else {
      developer.log(
        masked,
        level: 1000,
        error: _maskError(error),
        stackTrace: stackTrace,
      );
    }
  }

  /// Успех операции ЗЕЛЁНЫМ (dev/staging). Внутренний core-метод: прикладной
  /// код вызывает его через семантический слой `AppLoggerEvents` (app_events).
  void success(String message) {
    if (_verbose) talker.logCustom(SuccessLog(mask(message)));
  }

  /// Проброс кастомного цветного лога (например из `AppBlocObserver`).
  /// Только для core/app; в prod — no-op.
  void logCustom(TalkerLog log) {
    if (_verbose) talker.logCustom(log);
  }

  /// Пойманное исключение в общий канал (async-зона, `Bloc.onError`,
  /// `FlutterError`). В prod уходит в системный лог как error.
  void handle(Object exception, [StackTrace? stackTrace, String? message]) {
    final masked = message == null ? null : mask(message);
    final safeError = _maskError(exception)!;
    if (_verbose) {
      talker.handle(safeError, stackTrace, masked);
    } else {
      developer.log(
        masked ?? 'error',
        level: 1000,
        error: safeError,
        stackTrace: stackTrace,
      );
    }
  }
}
