import 'package:database/src/tables/sync_columns.dart';
import 'package:drift/drift.dart';

/// Записи к врачу — ядро эталонной фичи (offline-first запись, §13.3).
class Appointments extends Table with SyncColumns {
  TextColumn get patientId => text()();

  TextColumn get doctorId => text()();

  TextColumn get clinicId => text()();

  DateTimeColumn get slotAt => dateTime()();

  /// Предметный статус (booked/cancelled/…) — доменный enum появится в фиче.
  TextColumn get status => text()();
}
