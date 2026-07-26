import 'package:bloc_test/bloc_test.dart';
import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:feature_auth/src/domain/failures/auth_failure.dart';
import 'package:feature_auth/src/domain/usecases/get_biometric_support.dart';
import 'package:feature_auth/src/domain/usecases/unlock_with_biometrics.dart';
import 'package:feature_auth/src/domain/usecases/unlock_with_pin.dart';
import 'package:feature_auth/src/presentation/bloc/app_lock_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foundation/foundation.dart';
import 'package:mocktail/mocktail.dart';

class _MockUnlockWithPin extends Mock implements UnlockWithPin {}

class _MockUnlockWithBiometrics extends Mock implements UnlockWithBiometrics {}

class _MockGetBiometricSupport extends Mock implements GetBiometricSupport {}

void main() {
  const support = BiometricSupport(
    available: true,
    enabled: true,
    kinds: {BiometricKind.face},
  );

  late _MockUnlockWithPin unlockWithPin;
  late _MockUnlockWithBiometrics unlockWithBiometrics;
  late _MockGetBiometricSupport getSupport;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const UnlockWithPinParams(rawPin: ''));
    registerFallbackValue(
      const UnlockWithBiometricsParams(localizedReason: ''),
    );
  });

  setUp(() {
    unlockWithPin = _MockUnlockWithPin();
    unlockWithBiometrics = _MockUnlockWithBiometrics();
    getSupport = _MockGetBiometricSupport();
  });

  AppLockBloc build() =>
      AppLockBloc(unlockWithPin, unlockWithBiometrics, getSupport);

  group('AppLockViewOpened', () {
    blocTest<AppLockBloc, AppLockState>(
      'загружает биометрические возможности',
      build: build,
      setUp: () => when(() => getSupport(any()))
          .thenAnswer((_) async => const Right(support)),
      act: (bloc) => bloc.add(const AppLockViewOpened()),
      expect: () => [
        const AppLockState(support: support),
      ],
    );

    blocTest<AppLockBloc, AppLockState>(
      'отказ загрузки не блокирует экран (PIN работает всегда)',
      build: build,
      setUp: () => when(() => getSupport(any()))
          .thenAnswer((_) async => const Left(StorageFailure())),
      act: (bloc) => bloc.add(const AppLockViewOpened()),
      expect: () => const <AppLockState>[],
    );
  });

  group('PinSubmitted', () {
    blocTest<AppLockBloc, AppLockState>(
      'успех: checking → unlocked',
      build: build,
      setUp: () => when(() => unlockWithPin(any()))
          .thenAnswer((_) async => const Right(null)),
      act: (bloc) => bloc.add(const PinSubmitted(rawPin: '2749')),
      expect: () => [
        const AppLockState(phase: AppLockPhase.checking),
        const AppLockState(phase: AppLockPhase.unlocked),
      ],
    );

    blocTest<AppLockBloc, AppLockState>(
      'неверный PIN: checking → failure с WrongPinFailure',
      build: build,
      setUp: () => when(() => unlockWithPin(any())).thenAnswer(
        (_) async => const Left(WrongPinFailure(attemptsLeft: 3)),
      ),
      act: (bloc) => bloc.add(const PinSubmitted(rawPin: '2749')),
      expect: () => [
        const AppLockState(phase: AppLockPhase.checking),
        const AppLockState(
          phase: AppLockPhase.failure,
          failure: WrongPinFailure(attemptsLeft: 3),
        ),
      ],
    );

    blocTest<AppLockBloc, AppLockState>(
      'локаут: checking → lockedOut',
      build: build,
      setUp: () => when(() => unlockWithPin(any())).thenAnswer(
        (_) async =>
            const Left(LockedOutFailure(retryAfter: Duration(seconds: 30))),
      ),
      act: (bloc) => bloc.add(const PinSubmitted(rawPin: '2749')),
      expect: () => [
        const AppLockState(phase: AppLockPhase.checking),
        const AppLockState(
          phase: AppLockPhase.lockedOut,
          failure: LockedOutFailure(retryAfter: Duration(seconds: 30)),
        ),
      ],
    );

    blocTest<AppLockBloc, AppLockState>(
      'droppable: повторный сабмит во время проверки отброшен',
      build: build,
      setUp: () => when(() => unlockWithPin(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return const Right(null);
      }),
      act: (bloc) => bloc
        ..add(const PinSubmitted(rawPin: '2749'))
        ..add(const PinSubmitted(rawPin: '2749')),
      wait: const Duration(milliseconds: 100),
      verify: (_) => verify(() => unlockWithPin(any())).called(1),
    );
  });

  group('BiometricPressed', () {
    blocTest<AppLockBloc, AppLockState>(
      'успех биометрии → unlocked',
      build: build,
      setUp: () => when(() => unlockWithBiometrics(any()))
          .thenAnswer((_) async => const Right(null)),
      act: (bloc) => bloc.add(const BiometricPressed(localizedReason: 'r')),
      expect: () => [
        const AppLockState(phase: AppLockPhase.checking),
        const AppLockState(phase: AppLockPhase.unlocked),
      ],
    );

    blocTest<AppLockBloc, AppLockState>(
      'отмена диалога → failure с BiometricDismissedFailure',
      build: build,
      setUp: () => when(() => unlockWithBiometrics(any())).thenAnswer(
        (_) async => const Left(BiometricDismissedFailure()),
      ),
      act: (bloc) => bloc.add(const BiometricPressed(localizedReason: 'r')),
      expect: () => [
        const AppLockState(phase: AppLockPhase.checking),
        const AppLockState(
          phase: AppLockPhase.failure,
          failure: BiometricDismissedFailure(),
        ),
      ],
    );
  });

  test('события с PIN не раскрывают секрет в toString', () {
    expect(
      const PinSubmitted(rawPin: '2749').toString(),
      isNot(contains('2749')),
    );
  });
}
