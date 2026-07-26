import 'package:auto_route/auto_route.dart';
import 'package:core/src/logging/app_logger_impl.dart';
import 'package:flutter/widgets.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Наблюдатели навигации для `MaterialApp.router` (§11.2, ADR-012).
///
/// [AutoRouteObserver] нужен `AutoRouteAware`-экранам (auto-refresh) и сам
/// ничего не логирует — это разные ответственности, поэтому [TalkerRouteObserver]
/// добавляется ВТОРЫМ (пробел первоисточника: одного AutoRouteObserver мало для
/// логов переходов). В prod Talker выключен → второй observer не добавляется.
List<NavigatorObserver> buildNavigatorObservers(TalkerAppLogger logger) => [
  AutoRouteObserver(),
  if (logger.isVerbose) TalkerRouteObserver(logger.talker),
];

/// Экран журнала логов Talker — ТОЛЬКО dev/staging, за скрытым debug-жестом.
/// В prod Talker выключен → возвращает null (входа на экран нет вовсе).
///
/// Внимание (§15): экран показывает историю логов «как есть» — она уже
/// PHI-маскирована на входе ([TalkerAppLogger]), поэтому безопасна; но самого
/// экрана в prod-сборке не существует.
Widget? talkerLogsScreen(TalkerAppLogger logger) =>
    logger.isVerbose ? TalkerScreen(talker: logger.talker) : null;
