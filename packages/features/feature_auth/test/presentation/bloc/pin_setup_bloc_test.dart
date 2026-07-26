import 'package:bloc_test/bloc_test.dart';
import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:feature_auth/src/domain/usecases/get_biometric_support.dart';
import 'package:feature_auth/src/domain/usecases/set_biometric_enabled.dart';
import 'package:feature_auth/src/domain/usecases/setup_pin.dart';
import 'package:feature_auth/src/presentation/bloc/pin_setup_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foundation/foundation.dart';
import 'package:mocktail/mocktail.dart';

class _MockSetupPin extends Mock implements SetupPin {}

class _MockSetBiometricEnabled extends Mock implements SetBiometricEnabled {}

class _MockGetBiometricSupport extends Mock implements GetBiometricSupport {}

void main() {
  const withBiometrics = BiometricSupport(
    available: true,
    enabled: false,
    kinds: {BiometricKind.fingerprint},
  );

  late _MockSetupPin setupPin;
  late _MockSetBiometricEnabled setBiometricEnabled;
  late _MockGetBiometricSupport getSupport;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const SetupPinParams(rawPin: ''));
    registerFallbackValue(const SetBiometricEnabledParams(enabled: false));
  });

  setUp(() {
    setupPin = _MockSetupPin();
    setBiometricEnabled = _MockSetBiometricEnabled();
    getSupport = _MockGetBiometricSupport();
  });

  PinSetupBloc build() =>
      PinSetupBloc(setupPin, setBiometricEnabled, getSupport);

  group('NewPinEntered', () {
    blocTest<PinSetupBloc, PinSetupState>(
      'валидный PIN → шаг подтверждения',
      build: build,
      act: (bloc) => bloc.add(const NewPinEntered(rawPin: '2749')),
      expect: () => [
        const PinSetupState(step: PinSetupStep.confirmPin),
      ],
    );

    blocTest<PinSetupBloc, PinSetupState>(
      'тривиальный PIN → ошибка pin_trivial, остаёмся на вводе',
      build: build,
      act: (bloc) => bloc.add(const NewPinEntered(rawPin: '1234')),
      expect: () => [
        const PinSetupState(errorCode: 'pin_trivial'),
      ],
    );

    blocTest<PinSetupBloc, PinSetupState>(
      'та же ошибка дважды подряд → промежуточный сброс, listener видит оба',
      build: build,
      act: (bloc) => bloc
        ..add(const NewPinEntered(rawPin: '1111'))
        ..add(const NewPinEntered(rawPin: '2222')),
      expect: () => [
        // Без промежуточного сброса второй emit был бы подавлен (Equatable)
        // и view не очистил бы буфер — клавиатура осталась бы мёртвой.
        const PinSetupState(errorCode: 'pin_trivial'),
        const PinSetupState(),
        const PinSetupState(errorCode: 'pin_trivial'),
      ],
    );
  });

  group('ConfirmationEntered', () {
    blocTest<PinSetupBloc, PinSetupState>(
      'совпало + биометрия доступна → saving → biometricOffer',
      build: build,
      setUp: () {
        when(() => getSupport(any()))
            .thenAnswer((_) async => const Right(withBiometrics));
        when(() => setupPin(any()))
            .thenAnswer((_) async => const Right(null));
      },
      act: (bloc) async {
        bloc
          ..add(const PinSetupStarted())
          ..add(const NewPinEntered(rawPin: '2749'))
          ..add(const ConfirmationEntered(rawPin: '2749'));
      },
      expect: () => [
        const PinSetupState(support: withBiometrics),
        const PinSetupState(
          step: PinSetupStep.confirmPin,
          support: withBiometrics,
        ),
        const PinSetupState(step: PinSetupStep.saving, support: withBiometrics),
        const PinSetupState(
          step: PinSetupStep.biometricOffer,
          support: withBiometrics,
        ),
      ],
      verify: (_) {
        final params =
            verify(() => setupPin(captureAny())).captured.single;
        expect((params as SetupPinParams).rawPin, '2749');
      },
    );

    blocTest<PinSetupBloc, PinSetupState>(
      'совпало, биометрии нет → saving → done',
      build: build,
      setUp: () => when(() => setupPin(any()))
          .thenAnswer((_) async => const Right(null)),
      act: (bloc) => bloc
        ..add(const NewPinEntered(rawPin: '2749'))
        ..add(const ConfirmationEntered(rawPin: '2749')),
      expect: () => [
        const PinSetupState(step: PinSetupStep.confirmPin),
        const PinSetupState(step: PinSetupStep.saving),
        const PinSetupState(step: PinSetupStep.done),
      ],
    );

    blocTest<PinSetupBloc, PinSetupState>(
      'не совпало → pin_mismatch, мастер начинается заново',
      build: build,
      act: (bloc) => bloc
        ..add(const NewPinEntered(rawPin: '2749'))
        ..add(const ConfirmationEntered(rawPin: '3197')),
      expect: () => [
        const PinSetupState(step: PinSetupStep.confirmPin),
        const PinSetupState(errorCode: 'pin_mismatch'),
      ],
      verify: (_) => verifyNever(() => setupPin(any())),
    );

    blocTest<PinSetupBloc, PinSetupState>(
      'сбой сохранения → generic, назад к вводу',
      build: build,
      setUp: () => when(() => setupPin(any()))
          .thenAnswer((_) async => const Left(StorageFailure())),
      act: (bloc) => bloc
        ..add(const NewPinEntered(rawPin: '2749'))
        ..add(const ConfirmationEntered(rawPin: '2749')),
      expect: () => [
        const PinSetupState(step: PinSetupStep.confirmPin),
        const PinSetupState(step: PinSetupStep.saving),
        const PinSetupState(errorCode: 'generic'),
      ],
    );
  });

  group('BiometricOfferAnswered', () {
    blocTest<PinSetupBloc, PinSetupState>(
      'согласие → включаем биометрию → done',
      build: build,
      setUp: () => when(() => setBiometricEnabled(any()))
          .thenAnswer((_) async => const Right(null)),
      act: (bloc) => bloc.add(const BiometricOfferAnswered(accepted: true)),
      expect: () => [
        const PinSetupState(step: PinSetupStep.done),
      ],
      verify: (_) {
        final params =
            verify(() => setBiometricEnabled(captureAny())).captured.single;
        expect((params as SetBiometricEnabledParams).enabled, isTrue);
      },
    );

    blocTest<PinSetupBloc, PinSetupState>(
      'отказ → done без включения',
      build: build,
      act: (bloc) => bloc.add(const BiometricOfferAnswered(accepted: false)),
      expect: () => [
        const PinSetupState(step: PinSetupStep.done),
      ],
      verify: (_) => verifyNever(() => setBiometricEnabled(any())),
    );
  });

  test('события с PIN не раскрывают секрет в toString', () {
    expect(
      const NewPinEntered(rawPin: '2749').toString(),
      isNot(contains('2749')),
    );
    expect(
      const ConfirmationEntered(rawPin: '2749').toString(),
      isNot(contains('2749')),
    );
  });
}
