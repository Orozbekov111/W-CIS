import 'package:core/src/logging/app_logger_impl.dart';
import 'package:flutter/foundation.dart';

/// Сводит синхронные каналы ошибок Flutter в общий канал логгера (§11.2,
/// ADR-012). Вызывается в `bootstrap` сразу после готовности логгера и ДО
/// `runApp`, чтобы не потерять ошибки первого кадра.
///
/// Третий канал — async-ошибки — ловит `runZonedGuarded` в самом `bootstrap`
/// (обёртка вокруг `runApp`): его нельзя вынести в функцию, он должен охватывать
/// весь запуск. Итог — три источника (`FlutterError` · `PlatformDispatcher` ·
/// zone) сходятся в один [TalkerAppLogger].
void installFlutterErrorHandlers(TalkerAppLogger logger) {
  FlutterError.onError = (details) =>
      logger.handle(details.exception, details.stack, details.summary.toString());

  PlatformDispatcher.instance.onError = (error, stack) {
    logger.handle(error, stack, 'PlatformDispatcher');
    // Намеренно не роняем процесс: warning+ уже в системном логе; проброс
    // в crash_reporter — отдельный цикл (зафиксировано в ADR-012 как пробел).
    return true;
  };
}
