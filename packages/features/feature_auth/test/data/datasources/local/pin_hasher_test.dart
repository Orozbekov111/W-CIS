import 'dart:typed_data';

import 'package:feature_auth/src/data/datasources/local/pin_hasher.dart';
import 'package:test/test.dart';

void main() {
  const hasher = PinHasher();

  group('PinHasher', () {
    test('соответствует официальному вектору PBKDF2-HMAC-SHA256 (RFC 7914 §11)',
        () async {
      // P="passwd", S="salt", c=1, первые 32 байта dk.
      final dk = await hasher.derive(
        pin: 'passwd',
        salt: Uint8List.fromList('salt'.codeUnits),
        iterations: 1,
      );
      const expected = '55ac046e56e3089fec1691c22544b605'
          'f94185216dde0465e68b9d57c20dacbc';
      expect(_hex(dk), expected);
    });

    test('детерминизм: одинаковые вход и соль → одинаковый ключ', () async {
      final salt = hasher.generateSalt();
      final a = await hasher.derive(pin: '2749', salt: salt, iterations: 500);
      final b = await hasher.derive(pin: '2749', salt: salt, iterations: 500);
      expect(_hex(a), _hex(b));
    });

    test('разная соль → разный ключ (радужные таблицы бесполезны)', () async {
      final a = await hasher.derive(
        pin: '2749',
        salt: hasher.generateSalt(),
        iterations: 500,
      );
      final b = await hasher.derive(
        pin: '2749',
        salt: hasher.generateSalt(),
        iterations: 500,
      );
      expect(_hex(a), isNot(_hex(b)));
    });

    test('соль криптослучайна и уникальна', () {
      final salts = {for (var i = 0; i < 50; i++) _hex(hasher.generateSalt())};
      expect(salts, hasLength(50));
      expect(hasher.generateSalt(), hasLength(32));
    });

    test('constantTimeEquals: равенство и любые расхождения', () {
      final a = Uint8List.fromList(List.generate(32, (i) => i));
      final same = Uint8List.fromList(List.generate(32, (i) => i));
      final diffLast = Uint8List.fromList([...a]..last = 255);
      final diffLen = Uint8List.fromList(a.sublist(0, 31));

      expect(hasher.constantTimeEquals(a, same), isTrue);
      expect(hasher.constantTimeEquals(a, diffLast), isFalse);
      expect(hasher.constantTimeEquals(a, diffLen), isFalse);
    });

    test('боевые параметры отрабатывают за разумное время', () async {
      final watch = Stopwatch()..start();
      await hasher.derive(pin: '2749', salt: hasher.generateSalt());
      watch.stop();
      // Информативный порог: заметное превышение на CI — сигнал пересмотреть
      // iterations (ADR-013), а не «мигающий» тест — потолок щедрый.
      expect(watch.elapsed, lessThan(const Duration(seconds: 10)));
    }, timeout: const Timeout(Duration(seconds: 30)));
  });
}

String _hex(Uint8List bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
