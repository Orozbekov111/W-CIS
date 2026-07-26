import 'package:feature_auth/src/domain/repositories/app_lock_repository.dart';
import 'package:feature_auth/src/domain/usecases/setup_pin.dart';
import 'package:feature_auth/src/domain/value_objects/pin_code.dart';
import 'package:foundation/foundation.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class _MockAppLockRepository extends Mock implements AppLockRepository {}

void main() {
  late _MockAppLockRepository repository;
  late SetupPin usecase;

  setUpAll(() {
    registerFallbackValue(
      PinCode.create('2749').getOrElse(() => fail('fallback')),
    );
  });

  setUp(() {
    repository = _MockAppLockRepository();
    usecase = SetupPin(repository);
  });

  test('валидный ввод → репозиторий вызван с VO', () async {
    when(() => repository.setupPin(any()))
        .thenAnswer((_) async => const Right(null));

    final result = await usecase(const SetupPinParams(rawPin: '2749'));

    expect(result.isRight, isTrue);
    final captured =
        verify(() => repository.setupPin(captureAny())).captured.single;
    expect((captured as PinCode).value, '2749');
  });

  test('невалидный ввод → Left(ValidationFailure), репозиторий не тронут',
      () async {
    final result = await usecase(const SetupPinParams(rawPin: '1234'));

    expect(result.isLeft, isTrue);
    result.fold(
      (failure) => expect(failure, isA<ValidationFailure>()),
      (_) => fail('ожидался Left'),
    );
    verifyNever(() => repository.setupPin(any()));
  });

  test('params.toString не раскрывает секрет', () {
    expect(
      const SetupPinParams(rawPin: '2749').toString(),
      isNot(contains('2749')),
    );
  });
}
