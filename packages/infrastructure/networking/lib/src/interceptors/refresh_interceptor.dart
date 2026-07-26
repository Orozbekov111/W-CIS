import 'package:dio/dio.dart';

/// Обновление сессии по 401 (эталон §7.2). QueuedInterceptor сериализует
/// обработку: пять параллельных 401 не устроят пять гонок refresh — гонки
/// с ротацией refresh-токена разлогинили бы пользователя.
///
/// Поколения токена: запрос помнит поколение на момент отправки; если к моменту
/// его 401 токен уже обновлён (поколение выросло) — запрос просто повторяется,
/// повторный refresh не дёргается. Так «очередь повторяется, refresh — один».
final class RefreshInterceptor extends QueuedInterceptor {
  RefreshInterceptor({
    required this._dio,
    required this._refreshSession,
    required this._onSessionExpired,
  });

  static const _generationKey = 'auth_generation';

  /// Флаг «уже повторён после refresh»: второй 401 того же запроса уходит
  /// с ошибкой, а не в бесконечный цикл refresh→повтор→401 (доступ отозван
  /// при живом refresh-эндпоинте).
  static const _retriedKey = 'auth_retried';

  final Dio Function() _dio;

  /// true — сессия обновлена (feature_auth сохранил новую пару токенов).
  final Future<bool> Function() _refreshSession;

  /// refresh не удался → глобальный logout через feature_auth.
  final Future<void> Function() _onSessionExpired;

  int _generation = 0;

  /// Поколение, для которого refresh провалился: его очередь уходит с ошибкой
  /// сразу — иначе N параллельных 401 дали бы N попыток refresh и N logout.
  int _deadGeneration = -1;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_generationKey] = _generation;
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) return handler.next(err);
    if (err.requestOptions.extra[_retriedKey] == true) {
      return handler.next(err);
    }

    final sentGeneration =
        err.requestOptions.extra[_generationKey] as int? ?? -1;
    if (sentGeneration <= _deadGeneration) return handler.next(err);

    if (sentGeneration == _generation) {
      // Первый 401 текущего поколения — единственный, кто обновляет сессию.
      final refreshed = await _refreshSession();
      if (!refreshed) {
        // Хороним ТЕКУЩЕЕ поколение и открываем новое: после ре-логина
        // запросы не должны наследовать «мёртвое» поколение — иначе refresh
        // остался бы выключенным до перезапуска приложения.
        _deadGeneration = _generation;
        _generation++;
        await _onSessionExpired();
        return handler.next(err);
      }
      _generation++;
    }

    try {
      // Повтор исходного запроса: AuthInterceptor подставит уже новый токен.
      final options = err.requestOptions
        ..extra[_generationKey] = _generation
        ..extra[_retriedKey] = true;
      handler.resolve(await _dio().fetch<Object?>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}
