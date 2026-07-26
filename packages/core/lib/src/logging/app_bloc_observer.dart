import 'package:bloc/bloc.dart';
import 'package:core/src/logging/app_logger_impl.dart';
import 'package:core/src/logging/app_logs.dart';

/// Единый ЦВЕТНОЙ наблюдатель всех Bloc/Cubit (эталон §11.2, ADR-012) —
/// движок в core, регистрируется приложением (`Bloc.observer = ...`).
///
///  • dev/staging — событие (голубой) и переход (розовый) в общий Talker;
///    payload маскируется (§4.7 — toString событий/состояний может нести PHI)
///    и обрезается до 80 символов, чтобы толстый payload (DTO, списки)
///    не забивал журнал (важная деталь первоисточника);
///  • prod        — Talker выключен; сюда доходит только [onError] → общий
///    канал ошибок БЕЗ payload (PHI не утекает в телеметрию, §15).
final class AppBlocObserver extends BlocObserver {
  const AppBlocObserver(this._logger);

  final TalkerAppLogger _logger;

  static const _limit = 80;

  // Маскирование ДО обрезки: иначе усечённый телефон/ИНН уйдёт в лог сырым.
  static String _clip(Object? value) {
    final s = TalkerAppLogger.mask('$value');
    return s.length > _limit ? '${s.substring(0, _limit)}…' : s;
  }

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    _logger.logCustom(BlocEventLog('${bloc.runtimeType} ← ${_clip(event)}'));
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    _logger.logCustom(
      BlocTransitionLog(
        '${bloc.runtimeType}\n'
        'event:   ${_clip(transition.event)}\n'
        'current: ${_clip(transition.currentState)}\n'
        'next:    ${_clip(transition.nextState)}',
      ),
    );
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    // У Bloc тот же переход придёт в onTransition вместе с событием —
    // onChange логирует только Cubit'ы (LocaleCubit, ThemeCubit и т.п.).
    if (bloc is Bloc) return;
    _logger.logCustom(
      BlocTransitionLog(
        '${bloc.runtimeType}\n'
        'current: ${_clip(change.currentState)}\n'
        'next:    ${_clip(change.nextState)}',
      ),
    );
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    _logger.handle(error, stackTrace, '${bloc.runtimeType}');
  }
}
