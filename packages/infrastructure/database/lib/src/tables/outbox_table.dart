import 'package:drift/drift.dart';

/// Тип исходящей операции очереди.
enum OutboxOperation { create, update, delete }

/// Outbox — гарантия доставки офлайн-записей (эталон §13.1): операция и сущность
/// пишутся ОДНОЙ транзакцией в local datasource; `opId` делает повтор идемпотентным.
class OutboxEntries extends Table {
  TextColumn get opId => text()();

  TextColumn get entityType => text()();

  TextColumn get entityId => text()();

  TextColumn get operation => textEnum<OutboxOperation>()();

  /// Снимок данных операции (JSON) — очередь не зависит от текущего состояния строки.
  TextColumn get payload => text()();

  DateTimeColumn get createdAt => dateTime()();

  IntColumn get attempts => integer().withDefault(const Constant(0))();

  TextColumn get lastError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {opId};
}
