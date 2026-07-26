import 'package:feature_auth/src/domain/failures/auth_failure.dart';
import 'package:feature_auth/src/domain/repositories/app_lock_repository.dart';
import 'package:feature_auth/src/domain/usecases/unlock_with_biometrics.dart';
import 'package:foundation/foundation.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class _MockAppLockRepository extends Mock implements AppLockRepository {}

void main() {
  late _MockAppLockRepository repository;
  late UnlockWithBiometrics usecase;

  setUp(() {
    repository = _MockAppLockRepository();
    usecase = UnlockWithBiometrics(repository);
  });

  test('reason доносится до репозитория', () async {
    when(() => repository.unlockWithBiometrics(
          localizedReason: any(named: 'localizedReason'),
        )).thenAnswer((_) async => const Right(null));

    final result = await usecase(
      const UnlockWithBiometricsParams(localizedReason: 'Разблокируйте'),
    );

    expect(result.isRight, isTrue);
    verify(() => repository.unlockWithBiometrics(
          localizedReason: 'Разблокируйте',
        )).called(1);
  });

  test('отказ биометрии доносится без изменений', () async {
    when(() => repository.unlockWithBiometrics(
          localizedReason: any(named: 'localizedReason'),
        )).thenAnswer((_) async => const Left(BiometricDismissedFailure()));

    final result = await usecase(
      const UnlockWithBiometricsParams(localizedReason: 'r'),
    );

    result.fold(
      (failure) => expect(failure, isA<BiometricDismissedFailure>()),
      (_) => fail('ожидался Left'),
    );
  });
}
