import 'package:drift/drift.dart';
import 'package:foundation/foundation.dart';

/// Обязательные служебные колонки каждой синхронизируемой таблицы (эталон §13.1).
/// Таблица без миксина не участвует в синке — только осознанно, с комментарием.
mixin SyncColumns on Table {
  /// Клиентский UUID: сущность получает постоянный id в момент создания офлайн.
  TextColumn get id => text()();

  /// Серверная монотонная версия — база LWW; 0 = сервер ещё не подтверждал.
  IntColumn get rev => integer().withDefault(const Constant(0))();

  DateTimeColumn get updatedAt => dateTime()();

  TextColumn get syncStatus => textEnum<SyncStatus>()();

  /// Tombstone: удаление не стирает строку — иначе другие устройства «воскресят» её.
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
