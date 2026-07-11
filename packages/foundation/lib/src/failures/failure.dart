import 'package:equatable/equatable.dart';

/// Отказ на языке домена (эталон §6.2). Общий словарь — final-ветки ниже.
///
/// Корень не sealed осознанно: sealed запрещает наследников вне библиотеки,
/// а доменные отказы фич (SlotTakenFailure и т.п.) обязаны расширять Failure
/// у себя. Исчерпываемость switch живёт на двух уровнях: фича матчит свою
/// sealed-иерархию, ядро — ветки ниже (+ default на доменные).
abstract base class Failure extends Equatable {
  const Failure();

  @override
  List<Object?> get props => const [];
}

/// Сеть недоступна или запрос не дошёл.
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// Сессия невалидна: токен истёк/отозван, вход не выполнен.
final class AuthFailure extends Failure {
  const AuthFailure();
}

/// Доступ запрещён ролью (401 ≠ 403 — разные реакции клиента).
final class PermissionFailure extends Failure {
  const PermissionFailure();
}

/// Отказ валидации: машиночитаемые поле и код («slot_taken») — UI показывает точную причину.
final class ValidationFailure extends Failure {
  const ValidationFailure({required this.field, required this.code});

  final String field;
  final String code;

  @override
  List<Object?> get props => [field, code];
}

/// Сервер ответил ошибкой (5xx и прочие неожиданности).
final class ServerFailure extends Failure {
  const ServerFailure();
}

/// Локальное хранилище: БД/secure storage недоступны или повреждены.
final class StorageFailure extends Failure {
  const StorageFailure();
}

/// Конфликт синхронизации, неразрешимый автоматически (§9.3: показывается пользователю).
final class ConflictFailure extends Failure {
  const ConflictFailure();
}
