import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:feature_auth/src/domain/entities/lock_status.dart';
import 'package:feature_auth/src/domain/repositories/app_lock_repository.dart';
import 'package:feature_auth/src/domain/usecases/get_biometric_support.dart';
import 'package:feature_auth/src/domain/usecases/lock_app.dart';
import 'package:feature_auth/src/domain/usecases/set_biometric_enabled.dart';
import 'package:feature_auth/src/domain/usecases/watch_lock_status.dart';
import 'package:foundation/foundation.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class _MockAppLockRepository extends Mock implements AppLockRepository {}

/// Прокси-сценарии замка: у каждого — один вызов контракта (эталон §12.5:
/// цена прокси признана честно; политика появится здесь, не в блоках).
void main() {
  late _MockAppLockRepository repository;

  setUp(() => repository = _MockAppLockRepository());

  test('WatchLockStatus отдаёт стрим репозитория', () {
    when(repository.watchLockStatus)
        .thenAnswer((_) => Stream.value(LockStatus.locked));

    expect(
      WatchLockStatus(repository)(const NoParams()),
      emits(LockStatus.locked),
    );
  });

  test('GetBiometricSupport проксирует снимок возможностей', () async {
    const support = BiometricSupport(
      available: true,
      enabled: false,
      kinds: {BiometricKind.face},
    );
    when(repository.getBiometricSupport)
        .thenAnswer((_) async => const Right(support));

    final result = await GetBiometricSupport(repository)(const NoParams());

    expect(result.getOrElse(() => fail('Right')), support);
  });

  test('SetBiometricEnabled доносит флаг', () async {
    when(() => repository.setBiometricEnabled(enabled: any(named: 'enabled')))
        .thenAnswer((_) async => const Right(null));

    final result = await SetBiometricEnabled(repository)(
      const SetBiometricEnabledParams(enabled: true),
    );

    expect(result.isRight, isTrue);
    verify(() => repository.setBiometricEnabled(enabled: true)).called(1);
  });

  test('LockApp запирает через контракт', () async {
    when(repository.lock).thenAnswer((_) async => const Right(null));

    final result = await LockApp(repository)(const NoParams());

    expect(result.isRight, isTrue);
    verify(repository.lock).called(1);
  });
}
