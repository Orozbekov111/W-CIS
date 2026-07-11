import 'package:foundation/src/failures/failure.dart';

/// Исключение data-слоя, зеркальное [Failure] (эталон §6.3): datasource бросает,
/// repository_impl ловит и переводит — `on AppException catch (e) => Left(e.toFailure())`.
/// Выше data исключения не летают.
abstract base class AppException implements Exception {
  const AppException([this.message]);

  /// Техническая деталь для логов; в UI не показывается (там — перевод Failure).
  final String? message;

  Failure toFailure();

  @override
  String toString() => '$runtimeType(${message ?? ''})';
}

final class NetworkException extends AppException {
  const NetworkException([super.message]);

  @override
  Failure toFailure() => const NetworkFailure();
}

final class AuthException extends AppException {
  const AuthException([super.message]);

  @override
  Failure toFailure() => const AuthFailure();
}

final class PermissionException extends AppException {
  const PermissionException([super.message]);

  @override
  Failure toFailure() => const PermissionFailure();
}

final class ValidationException extends AppException {
  const ValidationException({required this.field, required this.code})
    : super('$field: $code');

  final String field;
  final String code;

  @override
  Failure toFailure() => ValidationFailure(field: field, code: code);
}

final class ServerException extends AppException {
  const ServerException([super.message, this.statusCode]);

  /// HTTP-статус, если известен, — для решений о ретрае в интерсепторах.
  final int? statusCode;

  @override
  Failure toFailure() => const ServerFailure();
}

final class StorageException extends AppException {
  const StorageException([super.message]);

  @override
  Failure toFailure() => const StorageFailure();
}

final class ConflictException extends AppException {
  const ConflictException([super.message]);

  @override
  Failure toFailure() => const ConflictFailure();
}
