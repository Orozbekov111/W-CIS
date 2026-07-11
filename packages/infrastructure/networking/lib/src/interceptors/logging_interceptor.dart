import 'package:dio/dio.dart';
import 'package:foundation/foundation.dart';

/// Лог запросов с маскированием PHI-полей (MASVS-STORAGE). В prod этот
/// интерсептор НЕ добавляется фабрикой вовсе — тел запросов в логах нет (§7.2).
final class LoggingInterceptor extends Interceptor {
  LoggingInterceptor(this._logger);

  final AppLogger _logger;

  /// Поля с персональными/медицинскими данными — значения не логируются никогда.
  static const _sensitiveKeys = {
    'name',
    'fullName',
    'fio',
    'inn',
    'pin',
    'password',
    'token',
    'refreshToken',
    'accessToken',
    'phone',
    'email',
    'address',
    'birthDate',
    'diagnosis',
    'prescription',
    'complaint',
    'notes',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.debug(
      '→ ${options.method} ${options.uri} ${_maskBody(options.data)}',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    _logger.debug(
      '← ${response.statusCode} ${response.requestOptions.uri} '
      '${_maskBody(response.data)}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.warning(
      '✗ ${err.requestOptions.method} ${err.requestOptions.uri} '
      '${err.type.name} ${err.response?.statusCode ?? ''}',
    );
    handler.next(err);
  }

  // Map матчится максимально широко (не только <String, dynamic>):
  // FormData/кастомные тела не должны просачиваться мимо маскирования.
  static Object? _maskBody(Object? body) => switch (body) {
    final Map<Object?, Object?> map => {
      for (final MapEntry(:key, :value) in map.entries)
        key: _sensitiveKeys.contains(key) ? '⟨скрыто⟩' : _maskBody(value),
    },
    final List<Object?> list => [for (final item in list) _maskBody(item)],
    null => '',
    _ => body,
  };
}
