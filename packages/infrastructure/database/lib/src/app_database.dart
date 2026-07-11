import 'dart:io';

import 'package:database/src/daos/appointments_dao.dart';
import 'package:database/src/daos/outbox_dao.dart';
import 'package:database/src/daos/patients_dao.dart';
import 'package:database/src/tables/appointments_table.dart';
import 'package:database/src/tables/audit_log_table.dart';
import 'package:database/src/tables/outbox_table.dart';
import 'package:database/src/tables/patients_table.dart';
import 'package:database/src/tables/prescriptions_table.dart';
import 'package:database/src/tables/sync_watermarks_table.dart';
import 'package:database/src/tables/visits_table.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
// SyncStatus нужен part-генерату (колонки textEnum в managers/companions).
import 'package:foundation/foundation.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

part 'app_database.g.dart';

/// Единая локальная БД экосистемы (эталон §8). Шифрование — SQLite3MultipleCiphers
/// через `package:sqlite3` (ADR-008); приложение подключает нативный источник
/// build-hook'ом в своём pubspec: `hooks: user_defines: sqlite3: source: sqlite3mc`.
@DriftDatabase(
  tables: [
    Patients,
    Appointments,
    Visits,
    Prescriptions,
    OutboxEntries,
    SyncWatermarks,
    AuditLogEntries,
  ],
  daos: [PatientsDao, AppointmentsDao, OutboxDao],
)
class AppDatabase extends _$AppDatabase {
  /// Для тестов и нестандартных сценариев — любой executor (например, memory).
  AppDatabase(super.e);

  /// Боевое открытие: ключ применяется ДО любых операций, затем runtime-проверка,
  /// что нативная библиотека действительно шифрует (ADR-008: защита от тихой
  /// подмены нешифрующей сборкой sqlite3).
  AppDatabase.encrypted({required File file, required String cipherKey})
    : super(_openEncrypted(file, cipherKey));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // Пошаговые миграции появляются вместе с schemaVersion 2+;
    // ротация ключа БД — всегда отдельная миграция (§8.1).
    onUpgrade: (m, from, to) async {},
  );

  static QueryExecutor _openEncrypted(File file, String cipherKey) =>
      NativeDatabase.createInBackground(
        file,
        setup: (rawDb) {
          final escaped = cipherKey.replaceAll("'", "''");
          rawDb.execute("PRAGMA key = '$escaped';");
          _ensureCipherActive(rawDb);
        },
      );

  static void _ensureCipherActive(sqlite.Database rawDb) {
    final cipher = rawDb.select('PRAGMA cipher;');
    if (cipher.isEmpty) {
      throw StateError(
        'БД открыта нешифрующей сборкой sqlite3 — запуск запрещён (ADR-008)',
      );
    }
  }
}
