import 'dart:typed_data';

import 'package:feature_auth/src/data/datasources/local/biometric_data_source.dart';
import 'package:feature_auth/src/data/datasources/local/pin_hasher.dart';
import 'package:feature_auth/src/data/datasources/local/pin_local_data_source.dart';
import 'package:feature_auth/src/data/models/pin_record.dart';
import 'package:feature_auth/src/data/repositories/app_lock_repository_impl.dart';
import 'package:feature_auth/src/domain/entities/biometric_support.dart';
import 'package:feature_auth/src/domain/entities/lock_status.dart';
import 'package:feature_auth/src/domain/failures/auth_failure.dart';
import 'package:feature_auth/src/domain/value_objects/pin_code.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foundation/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';

class _MockPinLocalDataSource extends Mock implements PinLocalDataSource {}

class _MockBiometricDataSource extends Mock implements BiometricDataSource {}

/// Фиксированное время (эталон §6.7): локаут проверяется без реальных задержек.
class _FixedClock implements Clock {
  _FixedClock(this._current);

  DateTime _current;

  void advanceBy(Duration delta) => _current = _current.add(delta);

  @override
  DateTime now() => _current;
}

void main() {
  const hasher = PinHasher();
  final pin = PinCode.create('2749').getOrElse(() => fail('valid pin'));
  final wrongPin = PinCode.create('3197').getOrElse(() => fail('valid pin'));
  final baseTime = DateTime.utc(2026, 7, 13, 12);

  late _MockPinLocalDataSource pins;
  late _MockBiometricDataSource biometrics;
  late _FixedClock clock;
  late AppLockRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      PinRecord(salt: Uint8List(32), verifier: Uint8List(32), iterations: 1),
    );
    registerFallbackValue(AttemptsRecord.clean);
  });

  setUp(() {
    pins = _MockPinLocalDataSource();
    biometrics = _MockBiometricDataSource();
    clock = _FixedClock(baseTime);
    repository = AppLockRepositoryImpl(pins, biometrics, hasher, clock);
    when(() => pins.writePinRecord(any())).thenAnswer((_) async {});
    when(() => pins.writeAttempts(any())).thenAnswer((_) async {});
  });

  /// Живая запись верификатора для pin с малыми итерациями (скорость тестов).
  Future<PinRecord> recordFor(PinCode source) async {
    final salt = hasher.generateSalt();
    final verifier =
        await hasher.derive(pin: source.value, salt: salt, iterations: 100);
    return PinRecord(salt: salt, verifier: verifier, iterations: 100);
  }

  group('watchLockStatus', () {
    test('без PIN → notConfigured', () async {
      when(pins.readPinRecord).thenAnswer((_) async => null);
      expect(await repository.watchLockStatus().first, LockStatus.notConfigured);
    });

    test('с PIN → locked; после разблокировки стрим отдаёт unlocked', () async {
      final record = await recordFor(pin);
      when(pins.readPinRecord).thenAnswer((_) async => record);
      when(pins.readAttempts).thenAnswer((_) async => AttemptsRecord.clean);

      expect(await repository.watchLockStatus().first, LockStatus.locked);

      final future = repository.watchLockStatus().take(2).toList();
      await repository.unlockWithPin(pin);
      expect(await future, [LockStatus.locked, LockStatus.unlocked]);
    });
  });

  group('unlockWithPin', () {
    test('верный PIN → Right, счётчики сброшены', () async {
      when(pins.readPinRecord).thenAnswer((_) => recordFor(pin));
      when(pins.readAttempts).thenAnswer((_) async => AttemptsRecord.clean);

      final result = await repository.unlockWithPin(pin);

      expect(result.isRight, isTrue);
      final cleared =
          verify(() => pins.writeAttempts(captureAny())).captured.single;
      expect((cleared as AttemptsRecord).failedCount, 0);
    });

    test('PIN не установлен → PinNotConfiguredFailure', () async {
      when(pins.readPinRecord).thenAnswer((_) async => null);

      final result = await repository.unlockWithPin(pin);

      result.fold(
        (f) => expect(f, isA<PinNotConfiguredFailure>()),
        (_) => fail('ожидался Left'),
      );
    });

    test('неверный PIN → WrongPinFailure с убывающим attemptsLeft', () async {
      when(pins.readPinRecord).thenAnswer((_) => recordFor(pin));
      when(pins.readAttempts)
          .thenAnswer((_) async => const AttemptsRecord(failedCount: 2));

      final result = await repository.unlockWithPin(wrongPin);

      result.fold(
        (f) => expect(
          f,
          isA<WrongPinFailure>().having((w) => w.attemptsLeft, 'left', 2),
        ),
        (_) => fail('ожидался Left'),
      );
      final saved =
          verify(() => pins.writeAttempts(captureAny())).captured.single;
      expect((saved as AttemptsRecord).failedCount, 3);
    });

    test('5-я неудача → локаут 30с; следующая — 60с (прогрессия)', () async {
      when(pins.readPinRecord).thenAnswer((_) => recordFor(pin));
      when(pins.readAttempts)
          .thenAnswer((_) async => const AttemptsRecord(failedCount: 4));

      final fifth = await repository.unlockWithPin(wrongPin);
      fifth.fold(
        (f) => expect(
          f,
          isA<LockedOutFailure>()
              .having((l) => l.retryAfter, 'retryAfter', const Duration(seconds: 30)),
        ),
        (_) => fail('ожидался Left'),
      );

      // Локаут истёк, но следующая неудача удваивает наказание.
      clock.advanceBy(const Duration(minutes: 5));
      when(pins.readAttempts)
          .thenAnswer((_) async => const AttemptsRecord(failedCount: 5));
      final sixth = await repository.unlockWithPin(wrongPin);
      sixth.fold(
        (f) => expect(
          f,
          isA<LockedOutFailure>()
              .having((l) => l.retryAfter, 'retryAfter', const Duration(minutes: 1)),
        ),
        (_) => fail('ожидался Left'),
      );
    });

    test('активный локаут отбивает даже верный PIN (без траты попытки)',
        () async {
      when(pins.readPinRecord).thenAnswer((_) => recordFor(pin));
      when(pins.readAttempts).thenAnswer(
        (_) async => AttemptsRecord(
          failedCount: 5,
          lockUntil: baseTime.add(const Duration(seconds: 20)),
        ),
      );

      final result = await repository.unlockWithPin(pin);

      result.fold(
        (f) => expect(
          f,
          isA<LockedOutFailure>()
              .having((l) => l.retryAfter, 'retryAfter', const Duration(seconds: 20)),
        ),
        (_) => fail('ожидался Left'),
      );
      verifyNever(() => pins.writeAttempts(any()));
    });

    test('прогрессия ограничена потолком 30 минут', () async {
      when(pins.readPinRecord).thenAnswer((_) => recordFor(pin));
      when(pins.readAttempts)
          .thenAnswer((_) async => const AttemptsRecord(failedCount: 30));

      final result = await repository.unlockWithPin(wrongPin);

      result.fold(
        (f) => expect(
          f,
          isA<LockedOutFailure>()
              .having((l) => l.retryAfter, 'retryAfter', const Duration(minutes: 30)),
        ),
        (_) => fail('ожидался Left'),
      );
    });

    test('сбой хранилища → Left(StorageFailure), не исключение', () async {
      when(pins.readPinRecord).thenThrow(const StorageException('boom'));

      final result = await repository.unlockWithPin(pin);

      result.fold(
        (f) => expect(f, isA<StorageFailure>()),
        (_) => fail('ожидался Left'),
      );
    });
  });

  group('setupPin', () {
    test('устанавливает верификатор, чистит счётчики, отпирает замок',
        () async {
      when(pins.readPinRecord).thenAnswer((_) async => null);

      final result = await repository.setupPin(pin);

      expect(result.isRight, isTrue);
      final record =
          verify(() => pins.writePinRecord(captureAny())).captured.single
              as PinRecord;
      expect(record.iterations, PinHasher.iterations);
      expect(record.salt, hasLength(32));
      expect(await repository.watchLockStatus().first, LockStatus.unlocked);
    });

    test('на запертом замке смена PIN запрещена', () async {
      when(pins.readPinRecord).thenAnswer((_) => recordFor(pin));

      final result = await repository.setupPin(wrongPin);

      result.fold(
        (f) => expect(f, isA<PermissionFailure>()),
        (_) => fail('ожидался Left'),
      );
      verifyNever(() => pins.writePinRecord(any()));
    });
  });

  group('unlockWithBiometrics', () {
    setUp(() async {
      when(pins.readPinRecord).thenAnswer((_) => recordFor(pin));
    });

    test('успех системного диалога → unlocked', () async {
      when(pins.isBiometricEnabled).thenAnswer((_) async => true);
      when(() => biometrics.authenticate(
            localizedReason: any(named: 'localizedReason'),
          )).thenAnswer((_) async => BiometricAuthResult.success);

      final result = await repository.unlockWithBiometrics(localizedReason: 'r');

      expect(result.isRight, isTrue);
      expect(await repository.watchLockStatus().first, LockStatus.unlocked);
    });

    test('биометрия не включена пользователем → BiometricUnavailableFailure',
        () async {
      when(pins.isBiometricEnabled).thenAnswer((_) async => false);

      final result = await repository.unlockWithBiometrics(localizedReason: 'r');

      result.fold(
        (f) => expect(f, isA<BiometricUnavailableFailure>()),
        (_) => fail('ожидался Left'),
      );
    });

    test('отмена диалога → BiometricDismissedFailure, счётчики PIN не тронуты',
        () async {
      when(pins.isBiometricEnabled).thenAnswer((_) async => true);
      when(() => biometrics.authenticate(
            localizedReason: any(named: 'localizedReason'),
          )).thenAnswer((_) async => BiometricAuthResult.dismissed);

      final result = await repository.unlockWithBiometrics(localizedReason: 'r');

      result.fold(
        (f) => expect(f, isA<BiometricDismissedFailure>()),
        (_) => fail('ожидался Left'),
      );
      verifyNever(() => pins.writeAttempts(any()));
    });
  });

  group('getBiometricSupport', () {
    test('собирает возможности устройства и выбор пользователя', () async {
      when(biometrics.isAvailable).thenAnswer((_) async => true);
      when(biometrics.getAvailableBiometrics)
          .thenAnswer((_) async => [BiometricType.face]);
      when(pins.isBiometricEnabled).thenAnswer((_) async => true);

      final result = await repository.getBiometricSupport();

      final support = result.getOrElse(() => fail('Right'));
      expect(support.available, isTrue);
      expect(support.enabled, isTrue);
      expect(support.kinds, {BiometricKind.face});
    });

    test('сенсора нет → available=false, enabled=false', () async {
      when(biometrics.isAvailable).thenAnswer((_) async => false);

      final support =
          (await repository.getBiometricSupport()).getOrElse(() => fail('R'));

      expect(support.available, isFalse);
      expect(support.enabled, isFalse);
      expect(support.kinds, isEmpty);
    });
  });

  group('setBiometricEnabled', () {
    test('включение без PIN запрещено', () async {
      when(pins.readPinRecord).thenAnswer((_) async => null);

      final result = await repository.setBiometricEnabled(enabled: true);

      result.fold(
        (f) => expect(f, isA<PinNotConfiguredFailure>()),
        (_) => fail('ожидался Left'),
      );
    });

    test('выключение всегда доступно', () async {
      when(() => pins.setBiometricEnabled(enabled: any(named: 'enabled')))
          .thenAnswer((_) async {});

      final result = await repository.setBiometricEnabled(enabled: false);

      expect(result.isRight, isTrue);
      verify(() => pins.setBiometricEnabled(enabled: false)).called(1);
    });
  });

  group('lock', () {
    test('с установленным PIN запирает', () async {
      when(pins.readPinRecord).thenAnswer((_) => recordFor(pin));
      when(pins.readAttempts).thenAnswer((_) async => AttemptsRecord.clean);
      await repository.unlockWithPin(pin);

      final result = await repository.lock();

      expect(result.isRight, isTrue);
      expect(await repository.watchLockStatus().first, LockStatus.locked);
    });

    test('без PIN — no-op (запирать нечего)', () async {
      when(pins.readPinRecord).thenAnswer((_) async => null);

      expect((await repository.lock()).isRight, isTrue);
      expect(await repository.watchLockStatus().first, LockStatus.notConfigured);
    });
  });
}
