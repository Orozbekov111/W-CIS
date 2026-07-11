import 'package:drift/drift.dart';

/// Курсор «до какого rev таблица синхронизирована» — по КАЖДОЙ таблице (§13.1):
/// глобальный курсор заставлял бы перекачивать всё при отставании одной таблицы.
class SyncWatermarks extends Table {
  /// Имя целевой таблицы курсора (`targetTable`: имя `tableName` занято drift API).
  TextColumn get targetTable => text()();

  IntColumn get rev => integer()();

  @override
  Set<Column<Object>> get primaryKey => {targetTable};
}
