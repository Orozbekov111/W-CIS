import 'package:database/database.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  late AppDatabase db;
  late OutboxDao dao;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = db.outboxDao;
  });
  tearDown(() => db.close());

  OutboxEntriesCompanion op(String id, DateTime createdAt) =>
      OutboxEntriesCompanion.insert(
        opId: id,
        entityType: 'appointment',
        entityId: 'e-$id',
        operation: OutboxOperation.create,
        payload: '{}',
        createdAt: createdAt,
      );

  test('nextBatch отдаёт строго FIFO по createdAt', () async {
    await dao.enqueue(op('b', DateTime.utc(2026, 7, 12, 10, 1)));
    await dao.enqueue(op('a', DateTime.utc(2026, 7, 12, 10)));
    await dao.enqueue(op('c', DateTime.utc(2026, 7, 12, 10, 2)));

    final batch = await dao.nextBatch();
    expect(batch.map((e) => e.opId), ['a', 'b', 'c']);
  });

  test('markFailed инкрементит attempts и пишет lastError', () async {
    await dao.enqueue(op('x', DateTime.utc(2026, 7, 12)));

    await dao.markFailed(opId: 'x', error: 'timeout');
    await dao.markFailed(opId: 'x', error: 'HTTP 503');

    final entry = (await dao.nextBatch()).single;
    expect(entry.attempts, 2);
    expect(entry.lastError, 'HTTP 503');
  });

  test(
    'после потолка попыток операция уходит в dead-letter, но не теряется',
    () async {
      await dao.enqueue(op('dead', DateTime.utc(2026, 7, 12)));
      for (var i = 0; i < 8; i++) {
        await dao.markFailed(opId: 'dead', error: 'err $i');
      }

      expect(await dao.nextBatch(), isEmpty);
      final dead = await dao.watchDead().first;
      expect(dead.single.opId, 'dead');
    },
  );

  test('remove после успешной доставки + watchDepth падает до нуля', () async {
    await dao.enqueue(op('one', DateTime.utc(2026, 7, 12)));
    expect(await dao.watchDepth().first, 1);

    await dao.remove('one');
    expect(await dao.watchDepth().first, 0);
  });

  test(
    'повтор enqueue того же opId падает — дубль операции невозможен',
    () async {
      await dao.enqueue(op('same', DateTime.utc(2026, 7, 12)));
      expect(
        () => dao.enqueue(op('same', DateTime.utc(2026, 7, 12, 1))),
        throwsA(anything),
      );
    },
  );
}
