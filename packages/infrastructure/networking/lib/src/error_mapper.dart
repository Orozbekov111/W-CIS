import 'dart:io';

import 'package:dio/dio.dart';
import 'package:foundation/foundation.dart';

/// Единственное место, знающее HTTP-коды и типы DioException (эталон §7.3).
/// Дальше по слоям летит только типизированный AppException.
AppException mapDioException(DioException exception) {
  return switch (exception.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout ||
    DioExceptionType.connectionError => NetworkException(exception.message),
    // Провал пиннинга/TLS: канал не доверен — для клиента это «нет сети».
    DioExceptionType.badCertificate => const NetworkException(
      'untrusted certificate',
    ),
    // Отмена — штатное завершение (уход с экрана), не ошибка сервера.
    DioExceptionType.cancel => const NetworkException('cancelled'),
    DioExceptionType.badResponse => _mapResponse(exception),
    DioExceptionType.unknown =>
      exception.error is SocketException
          ? NetworkException(exception.message)
          : ServerException(exception.message),
  };
}

AppException _mapResponse(DioException exception) {
  final response = exception.response;
  final status = response?.statusCode ?? 0;

  return switch (status) {
    401 => const AuthException('unauthorized'),
    403 => const PermissionException('forbidden'),
    409 => const ConflictException('conflict'),
    400 || 422 => _mapValidation(response?.data, status),
    _ => ServerException('http $status', status),
  };
}

/// Машиночитаемый отказ валидации из контракта (§14): `{"code": "...", "field": "..."}`.
/// Тело не по контракту → честный ServerException, а не выдуманная валидация.
AppException _mapValidation(Object? body, int status) {
  // Специфичный паттерн раньше общего: {'errors': [...]} — тоже Map.
  final map = switch (body) {
    {'errors': [final Map<String, dynamic> first, ...]} => first,
    final Map<String, dynamic> m => m,
    _ => null,
  };

  final code = map?['code'];
  final field = map?['field'];
  if (code is String && field is String) {
    return ValidationException(field: field, code: code);
  }
  return ServerException('http $status without machine-readable body', status);
}
