import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:pointycastle/key_derivators/api.dart';
import 'package:pointycastle/key_derivators/pbkdf2.dart';
import 'package:pointycastle/macs/hmac.dart';

/// Верификатор PIN: PBKDF2-HMAC-SHA256 (ADR-013).
///
/// PIN никогда не хранится — только производный ключ + соль. Главные контроли
/// замка — hardware-backed secure storage и прогрессивный локаут (MASTG);
/// KDF — defense-in-depth против офлайн-перебора при компрометации хранилища.
/// Деривация гоняется в [Isolate.run] — сотни миллисекунд не блокируют UI.
@lazySingleton
final class PinHasher {
  const PinHasher();

  /// Итерации versioned вместе с верификатором (`v1` в записи хранения):
  /// смена значения = новая версия + перепрошивка при следующей установке PIN.
  /// 150k > минимума NIST SP 800-63B (10k); против 310k+ OWASP выбран UX-бюджет
  /// мобильной разблокировки — разбор противоречия в ADR-013.
  static const int iterations = 150000;

  static const int _saltLength = 32;
  static const int _keyLength = 32;

  /// Криптослучайная соль — новая на каждую установку PIN.
  Uint8List generateSalt() {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(_saltLength, (_) => random.nextInt(256)),
    );
  }

  /// Производный ключ. Чистая функция: (pin, salt, iterations) → 32 байта.
  Future<Uint8List> derive({
    required String pin,
    required Uint8List salt,
    int iterations = PinHasher.iterations,
  }) => Isolate.run(() => _pbkdf2(pin, salt, iterations));

  /// Сравнение в константное время: длительность не зависит от места
  /// первого расхождения (никакого раннего return).
  bool constantTimeEquals(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static Uint8List _pbkdf2(String pin, Uint8List salt, int iterations) {
    final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
      ..init(Pbkdf2Parameters(salt, iterations, _keyLength));
    return derivator.process(Uint8List.fromList(pin.codeUnits));
  }
}
