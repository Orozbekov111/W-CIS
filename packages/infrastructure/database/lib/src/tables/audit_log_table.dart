import 'package:drift/drift.dart';

/// Append-only след доступа к PHI (§15): только INSERT — UPDATE/DELETE запрещены
/// на уровне DAO и ревью. Уходит на сервер первым приоритетом синка.
class AuditLogEntries extends Table {
  IntColumn get seq => integer().autoIncrement()();

  /// Кто: id пользователя (врач/сотрудник), не ФИО — минимизация.
  TextColumn get actorId => text()();

  /// Что сделал: viewed · created · updated (словарь расширяется фичами).
  TextColumn get action => text()();

  TextColumn get entityType => text()();

  TextColumn get entityId => text()();

  DateTimeColumn get occurredAt => dateTime()();

  /// Отправлена ли запись на сервер (аудит синхронизируется первым, §9.1).
  BoolColumn get uploaded => boolean().withDefault(const Constant(false))();
}
