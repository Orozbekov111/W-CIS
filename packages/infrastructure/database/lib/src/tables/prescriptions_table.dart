import 'package:database/src/tables/sync_columns.dart';
import 'package:drift/drift.dart';

/// Назначения врача, привязаны к визиту.
class Prescriptions extends Table with SyncColumns {
  TextColumn get visitId => text()();

  TextColumn get title => text()();

  TextColumn get dosage => text().nullable()();

  DateTimeColumn get prescribedAt => dateTime()();
}
