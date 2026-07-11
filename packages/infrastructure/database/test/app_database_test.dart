import 'package:database/database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:foundation/foundation.dart';
import 'package:test/test.dart';

/// Схема и sync-колонки на in-memory БД. Шифрование (PRAGMA key/cipher)
/// проверяется интеграционным тестом на устройстве: на хосте нет sqlite3mc.
void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  PatientsCompanion patient(String id, String name) => PatientsCompanion.insert(
    id: id,
    fullName: name,
    updatedAt: DateTime.utc(2026, 7, 12),
    syncStatus: SyncStatus.pending,
  );

  test('onCreate создаёт все 7 таблиц', () async {
    final tables = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    final names = tables.map((r) => r.read<String>('name')).toSet();

    expect(
      names,
      containsAll({
        'patients',
        'appointments',
        'visits',
        'prescriptions',
        'outbox_entries',
        'sync_watermarks',
        'audit_log_entries',
      }),
    );
  });

  test('sync-колонки: дефолты rev=0 и isDeleted=false', () async {
    await db.patientsDao.upsertAll([patient('p1', 'Асан Асанов')]);

    final row = await db.select(db.patients).getSingle();
    expect(row.rev, 0);
    expect(row.isDeleted, isFalse);
    expect(row.syncStatus, SyncStatus.pending);
  });

  test('tombstone не отдаётся наружу: watchAll фильтрует isDeleted', () async {
    await db.patientsDao.upsertAll([
      patient('p1', 'Асан Асанов'),
      patient('p2', 'Бермет Бекова'),
    ]);
    await (db.update(db.patients)..where((t) => t.id.equals('p2'))).write(
      const PatientsCompanion(isDeleted: Value(true)),
    );

    final visible = await db.patientsDao.watchAll().first;
    expect(visible.map((p) => p.id), ['p1']);
  });

  test('upsert по клиентскому id обновляет строку, а не дублирует', () async {
    await db.patientsDao.upsertAll([patient('p1', 'Асан')]);
    await db.patientsDao.upsertAll([patient('p1', 'Асан Асанов')]);

    final rows = await db.select(db.patients).get();
    expect(rows, hasLength(1));
    expect(rows.single.fullName, 'Асан Асанов');
  });

  test('schemaVersion зафиксирован (миграции — пошагово с v2)', () {
    expect(db.schemaVersion, 1);
  });
}
