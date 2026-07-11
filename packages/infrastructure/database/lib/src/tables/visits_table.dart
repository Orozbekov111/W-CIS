import 'package:database/src/tables/sync_columns.dart';
import 'package:drift/drift.dart';

/// Визиты (приёмы) — история амбулаторной карты.
class Visits extends Table with SyncColumns {
  TextColumn get patientId => text()();

  TextColumn get doctorId => text()();

  DateTimeColumn get visitedAt => dateTime()();

  TextColumn get summary => text().nullable()();
}
