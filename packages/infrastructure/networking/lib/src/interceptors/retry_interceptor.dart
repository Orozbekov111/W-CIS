import 'dart:math';

import 'package:dio/dio.dart';
import 'package:networking/src/interceptors/connectivity_interceptor.dart';

/// Ретраи ТОЛЬКО идемпотентных GET (эталон §7.2): надёжность мутаций — задача
/// outbox, ретрай POST здесь = риск двойной записи к врачу. Экспоненциальный
/// backoff с джиттером: после сбоя сервера вся страна не бьёт по нему синхронно.
final class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this._dio,
    this.maxAttempts = 3,
    this.baseDelay = const Duration(milliseconds: 300),
    Random? random,
    Future<void> Function(Duration delay)? sleep,
  }) : assert(maxAttempts >= 1, 'maxAttempts — общее число попыток, минимум 1'),
       assert(baseDelay > Duration.zero, 'нулевая база ломает джиттер backoff'),
       _random = random ?? Random(),
       _sleep = sleep ?? Future<void>.delayed;

  static const _attemptKey = 'retry_attempt';

  final Dio Function() _dio;

  /// Потолок ОБЩЕГО числа попыток (исходный запрос + ретраи), а не только
  /// ретраев: 3 → один запрос и два повтора. Отсюда граница
  /// `attempt < maxAttempts - 1` в [onError].
  final int maxAttempts;
  final Duration baseDelay;
  final Random _random;
  final Future<void> Function(Duration delay) _sleep;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = options.extra[_attemptKey] as int? ?? 0;

    final retriable =
        // toUpperCase: datasource с Options(method: 'get') не должен молча
        // лишиться ретраев — сравнение по канонической форме метода.
        options.method.toUpperCase() == 'GET' &&
        attempt < maxAttempts - 1 &&
        _isTransient(err);
    if (!retriable) return handler.next(err);

    await _sleep(_backoff(attempt));
    try {
      options.extra[_attemptKey] = attempt + 1;
      handler.resolve(await _dio().fetch<Object?>(options));
    } on DioException catch (retryError) {
      // Известная цена повтора через _dio().fetch: сбой ретрая проходит
      // onError-конвейер второй раз и в dev-логе виден дважды.
      handler.next(retryError);
    }
  }

  /// Временные сбои: таймауты, обрыв соединения, 5xx. Ошибки клиента (4xx) — нет.
  /// Заведомый офлайн (метка ConnectivityInterceptor) — не временный сбой:
  /// смысл мгновенного fail — сразу отдать репозиторий в офлайн-ветку.
  bool _isTransient(DioException err) {
    if (err.requestOptions.extra[ConnectivityInterceptor.offlineKey] == true) {
      return false;
    }
    return switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badResponse => (err.response?.statusCode ?? 0) >= 500,
      _ => false,
    };
  }

  /// base·2^attempt + случайный джиттер [0; base).
  Duration _backoff(int attempt) =>
      baseDelay * (1 << attempt) +
      Duration(milliseconds: _random.nextInt(baseDelay.inMilliseconds));
}
