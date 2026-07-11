import 'package:foundation/foundation.dart';
import 'package:test/test.dart';

void main() {
  const left = Left<Failure, int>(NetworkFailure());
  const right = Right<Failure, int>(42);

  group('Either.fold', () {
    test('Left уходит в onLeft', () {
      final result = left.fold((f) => 'fail:$f', (v) => 'ok:$v');
      expect(result, 'fail:NetworkFailure()');
    });

    test('Right уходит в onRight', () {
      final result = right.fold((f) => 'fail', (v) => 'ok:$v');
      expect(result, 'ok:42');
    });
  });

  group('Either.map / flatMap', () {
    test('map преобразует только Right', () {
      expect(right.map((v) => v * 2), const Right<Failure, int>(84));
      expect(left.map((v) => v * 2), left);
    });

    test('flatMap цепляет успех и коротит на первом Left', () {
      Either<Failure, int> half(int v) => v.isEven
          ? Right(v ~/ 2)
          : const Left(ValidationFailure(field: 'value', code: 'odd'));

      expect(right.flatMap(half), const Right<Failure, int>(21));
      expect(
        const Right<Failure, int>(7).flatMap(half),
        const Left<Failure, int>(
          ValidationFailure(field: 'value', code: 'odd'),
        ),
      );
      expect(left.flatMap(half), left);
    });
  });

  group('getOrElse / флаги', () {
    test('Right отдаёт значение, Left — fallback', () {
      expect(right.getOrElse(() => 0), 42);
      expect(left.getOrElse(() => 0), 0);
    });

    test('isLeft / isRight', () {
      expect(left.isLeft, isTrue);
      expect(left.isRight, isFalse);
      expect(right.isRight, isTrue);
    });
  });

  group('равенство по значению', () {
    test('одинаковые ветки с одинаковым содержимым равны', () {
      expect(const Right<Failure, int>(42), right);
      expect(const Left<Failure, int>(NetworkFailure()), left);
      expect(right == const Right<Failure, int>(1), isFalse);
    });

    test('Left(x) никогда не равен Right(x)', () {
      const Either<int, int> l = Left(1);
      const Either<int, int> r = Right(1);
      expect(l == r, isFalse);
    });
  });

  test('исчерпывающий switch по sealed-веткам компилируется без default', () {
    // Сам факт компиляции switch ниже — гарантия sealed-исчерпываемости.
    const Either<Failure, int> either = right;
    final label = switch (either) {
      Left() => 'left',
      Right() => 'right',
    };
    expect(label, 'right');
  });
}
