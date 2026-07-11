import 'package:dio/dio.dart';

/// Источник знания «есть ли сеть». Реализацию даёт пакет sync (connectivity_plus,
/// этап 3) и связывает DI приложения; networking остаётся чистым Dart.
abstract interface class ConnectivityChecker {
  Future<bool> get isOnline;
}

/// Мгновенный fail в офлайне (эталон §7.2): без него репозиторий ждал бы
/// сетевой таймаут десятки секунд, прежде чем уйти в офлайн-ветку.
final class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor(this._checker);

  final ConnectivityChecker _checker;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (await _checker.isOnline) {
      handler.next(options);
    } else {
      handler.reject(
        DioException.connectionError(
          requestOptions: options,
          reason: 'device is offline',
        ),
      );
    }
  }
}
