import 'package:database/src/app_database.dart';
import 'package:database/src/tables/patients_table.dart';
import 'package:drift/drift.dart';

part 'patients_dao.g.dart';

/// Типизированные запросы по пациентам + реактивные watch() (§8.3).
/// Tombstone-строки наружу не отдаются никогда.
@DriftAccessor(tables: [Patients])
class PatientsDao extends DatabaseAccessor<AppDatabase>
    with _$PatientsDaoMixin {
  PatientsDao(super.attachedDatabase);

  Stream<List<Patient>> watchAll() =>
      (select(patients)
            ..where((t) => t.isDeleted.equals(false))
            ..orderBy([(t) => OrderingTerm.asc(t.fullName)]))
          .watch();

  Stream<Patient?> watchById(String id) =>
      (select(patients)
            ..where((t) => t.id.equals(id) & t.isDeleted.equals(false)))
          .watchSingleOrNull();

  /// Upsert батча из PULL-фазы синка: конфликт по id → строка обновляется.
  Future<void> upsertAll(List<PatientsCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(patients, rows));
}
