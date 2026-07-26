import 'package:feature_auth/src/domain/value_objects/pin_code.dart';
import 'package:foundation/foundation.dart';
import 'package:test/test.dart';

void main() {
  group('PinCode', () {
    test('валидный PIN создаётся', () {
      final result = PinCode.create('2749');
      expect(result.isRight, isTrue);
      expect(result.getOrElse(() => fail('ожидался Right')).value, '2749');
    });

    for (final (raw, code) in [
      ('274', 'pin_format'), // короче 4
      ('27491', 'pin_format'), // длиннее 4
      ('2a49', 'pin_format'), // не цифры
      ('2 49', 'pin_format'), // пробел
      ('', 'pin_format'), // пусто
      ('1111', 'pin_trivial'), // все одинаковые
      ('1234', 'pin_trivial'), // возрастающая
      ('4321', 'pin_trivial'), // убывающая
      ('0123', 'pin_trivial'), // возрастающая с нуля
    ]) {
      test('«$raw» отклоняется с кодом $code', () {
        final result = PinCode.create(raw);
        expect(result.isLeft, isTrue);
        result.fold(
          (failure) => expect(
            failure,
            isA<ValidationFailure>()
                .having((f) => f.field, 'field', 'pin')
                .having((f) => f.code, 'code', code),
          ),
          (_) => fail('ожидался Left'),
        );
      });
    }

    test('непоследовательные и неодинаковые цифры проходят', () {
      // «почти тривиальные» комбинации остаются валидными: правило — узкое.
      for (final raw in ['1212', '1357', '1122', '9182']) {
        expect(PinCode.create(raw).isRight, isTrue, reason: raw);
      }
    });

    test('toString не раскрывает секрет', () {
      final pin = PinCode.create('2749').getOrElse(() => fail('Right'));
      expect(pin.toString(), isNot(contains('2749')));
    });

    test('равенство по значению (Equatable)', () {
      expect(PinCode.create('2749'), equals(PinCode.create('2749')));
      expect(
        PinCode.create('2749'),
        isNot(equals(PinCode.create('3197'))),
      );
    });
  });
}
