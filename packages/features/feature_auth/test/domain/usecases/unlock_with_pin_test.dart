import 'package:feature_auth/src/domain/failures/auth_failure.dart';
import 'package:feature_auth/src/domain/repositories/app_lock_repository.dart';
import 'package:feature_auth/src/domain/usecases/unlock_with_pin.dart';
import 'package:feature_auth/src/domain/value_objects/pin_code.dart';
import 'package:foundation/foundation.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class _MockAppLockRepository extends Mock implements AppLockRepository {}

void main() {
  late _MockAppLockRepository repository;
  late UnlockWithPin usecase;

  setUpAll(() {
    registerFallbackValue(
      PinCode.create('2749').getOrElse(() => fail('fallback')),
    );
  });

  setUp(() {
    repository = _MockAppLockRepository();
    usecase = UnlockWithPin(repository);
  });

  test('валидный ввод проксируется в репозиторий', () async {
    when(() => repository.unlockWithPin(any()))
        .thenAnswer((_) async => const Right(null));

    final result = await usecase(const UnlockWithPinParams(rawPin: '2749'));

    expect(result.isRight, isTrue);
    verify(() => repository.unlockWithPin(any())).called(1);
  });

  test('отказ репозитория доносится без изменений', () async {
    when(() => repository.unlockWithPin(any()))
        .thenAnswer((_) async => const Left(WrongPinFailure(attemptsLeft: 2)));

    final result = await usecase(const UnlockWithPinParams(rawPin: '2749'));

    result.fold(
      (failure) => expect(
        failure,
        isA<WrongPinFailure>().having((f) => f.attemptsLeft, 'attemptsLeft', 2),
      ),
      (_) => fail('ожидался Left'),
    );
  });

  test('невалидная форма → Left до обращения к хранилищу (попытка не тратится)',
      () async {
    final result = await usecase(const UnlockWithPinParams(rawPin: 'abc'));

    expect(result.isLeft, isTrue);
    verifyNever(() => repository.unlockWithPin(any()));
  });
}
