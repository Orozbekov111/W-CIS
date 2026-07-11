import 'package:database/src/app_database.dart';
import 'package:database/src/tables/appointments_table.dart';
import 'package:drift/drift.dart';

part 'appointments_dao.g.dart';

/// Запросы по записям к врачу: реактивные списки — фундамент офлайн-чтения (§13.2).
@DriftAccessor(tables: [Appointments])
class AppointmentsDao extends DatabaseAccessor<AppDatabase>
    with _$AppointmentsDaoMixin {
  AppointmentsDao(super.attachedDatabase);

  Stream<List<Appointment>> watchByPatient(String patientId) =>
      (select(appointments)
            ..where(
              (t) => t.patientId.equals(patientId) & t.isDeleted.equals(false),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.slotAt)]))
          .watch();

  Future<void> upsertAll(List<AppointmentsCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(appointments, rows));

  /// Локальная вставка новой записи (optimistic, §13.3). Транзакцию
  /// «сущность + outbox» открывает local datasource фичи — DAO даёт примитив.
  Future<void> insertOne(AppointmentsCompanion row) =>
      into(appointments).insert(row);
}
