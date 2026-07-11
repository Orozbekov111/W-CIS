import 'package:database/src/tables/sync_columns.dart';
import 'package:drift/drift.dart';

/// Пациенты — общая сущность системы: один и тот же человек для citizen и doctor.
/// Предметные поля — черновик до реализации фич (ADR-004), анатомия колонок — нет.
class Patients extends Table with SyncColumns {
  TextColumn get fullName => text()();

  TextColumn get inn => text().nullable()();

  DateTimeColumn get birthDate => dateTime().nullable()();
}
