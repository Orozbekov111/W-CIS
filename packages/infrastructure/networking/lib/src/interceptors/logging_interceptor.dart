import 'package:dio/dio.dart';
import 'package:foundation/foundation.dart';

/// Лог запросов с маскированием PHI-полей (MASVS-STORAGE). В prod этот
/// интерсептор НЕ добавляется фабрикой вовсе — тел запросов в логах нет (§7.2).
final class LoggingInterceptor extends Interceptor {
  LoggingInterceptor(this._logger);

  final AppLogger _logger;

  static const _hidden = '⟨скрыто⟩';

  /// Поля с персональными/медицинскими данными — значения не логируются
  /// никогда. Хранятся в нормальной форме (lowercase, без «_»): сравнение
  /// через [_isSensitive] ловит и `fullName`, и `full_name`, и `Name`.
  static const _sensitiveKeys = {
    'name',
    'fullname',
    'fio',
    'inn',
    'pin',
    'password',
    'token',
    'refreshtoken',
    'accesstoken',
    'phone',
    'email',
    'address',
    'birthdate',
    'diagnosis',
    'prescription',
    'complaint',
    'notes',
  };

  static bool _isSensitive(Object? key) =>
      key is String &&
      _sensitiveKeys.contains(key.replaceAll('_', '').toLowerCase());

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.debug(
      '→ ${options.method} ${_maskUri(options.uri)} ${_maskBody(options.data)}',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    _logger.debug(
      '← ${response.statusCode} ${_maskUri(response.requestOptions.uri)} '
      '${_maskBody(response.data)}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.warning(
      '✗ ${err.requestOptions.method} ${_maskUri(err.requestOptions.uri)} '
      '${err.type.name} ${err.response?.statusCode ?? ''}',
    );
    handler.next(err);
  }

  /// Query-строка маскируется как тело: PHI в GET-параметрах (поиск по
  /// телефону/ФИО) не должен утекать в лог даже в dev/staging.
  static String _maskUri(Uri uri) {
    if (uri.queryParameters.isEmpty) return '$uri';
    return '${uri.replace(queryParameters: {
      for (final MapEntry(:key, :value) in uri.queryParameters.entries)
        key: _isSensitive(key) ? _hidden : value,
    })}';
  }

  // Map матчится максимально широко (не только <String, dynamic>), FormData
  // разобран явно — иначе он ушёл бы в ветку «как есть» мимо маскирования.
  static Object? _maskBody(Object? body) => switch (body) {
    final Map<Object?, Object?> map => {
      for (final MapEntry(:key, :value) in map.entries)
        key: _isSensitive(key) ? _hidden : _maskBody(value),
    },
    final List<Object?> list => [for (final item in list) _maskBody(item)],
    final FormData form => {
      for (final MapEntry(:key, :value) in form.fields)
        key: _isSensitive(key) ? _hidden : value,
      if (form.files.isNotEmpty) 'files': form.files.length,
    },
    null => '',
    _ => body,
  };
}
