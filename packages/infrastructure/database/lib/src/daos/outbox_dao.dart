import 'package:database/src/app_database.dart';
import 'package:database/src/tables/outbox_table.dart';
import 'package:drift/drift.dart';

part 'outbox_dao.g.dart';

/// Очередь исходящих операций (§13.4). Порядок строго FIFO по createdAt:
/// операции одной сущности применяются на сервере в порядке создания.
@DriftAccessor(tables: [OutboxEntries])
class OutboxDao extends DatabaseAccessor<AppDatabase> with _$OutboxDaoMixin {
  OutboxDao(super.attachedDatabase);

  Future<void> enqueue(OutboxEntriesCompanion op) =>
      into(outboxEntries).insert(op);

  /// Следующая пачка на отправку; записи с attempts ≥ ceiling — dead-letter,
  /// их движок синка не берёт (пользователь решает их судьбу вручную).
  Future<List<OutboxEntry>> nextBatch({
    int limit = 20,
    int attemptsCeiling = 8,
  }) =>
      (select(outboxEntries)
            ..where((t) => t.attempts.isSmallerThanValue(attemptsCeiling))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
            ..limit(limit))
          .get();

  /// Успешно доставлено — операция покидает очередь (идемпотентность держит opId).
  Future<void> remove(String opId) =>
      (delete(outboxEntries)..where((t) => t.opId.equals(opId))).go();

  /// Неудачная попытка: attempts+1 и текст ошибки — счётчик ведёт к dead-letter.
  Future<void> markFailed({required String opId, required String error}) =>
      customUpdate(
        'UPDATE outbox_entries SET attempts = attempts + 1, last_error = ? '
        'WHERE op_id = ?',
        variables: [Variable(error), Variable(opId)],
        updates: {outboxEntries},
      );

  /// Глубина очереди — главная метрика здоровья синка (§21).
  Stream<int> watchDepth() {
    final count = outboxEntries.opId.count();
    return (selectOnly(
      outboxEntries,
    )..addColumns([count])).map((row) => row.read(count) ?? 0).watchSingle();
  }

  /// Витрина dead-letter для UI «не удалось отправить» (§13.4).
  Stream<List<OutboxEntry>> watchDead({int attemptsCeiling = 8}) =>
      (select(outboxEntries)
            ..where((t) => t.attempts.isBiggerOrEqualValue(attemptsCeiling))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .watch();
}
