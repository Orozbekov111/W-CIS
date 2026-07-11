import 'package:foundation/foundation.dart';
import 'package:test/test.dart';

void main() {
  group('KgValidators.isValidInn', () {
    test('валидный ИНН: 14 цифр, первая 1 или 2', () {
      expect(KgValidators.isValidInn('12345678901234'), isTrue);
      expect(KgValidators.isValidInn('20101199012345'), isTrue);
    });

    test('невалидные: длина, буквы, первая цифра, пустота', () {
      expect(KgValidators.isValidInn('1234567890123'), isFalse); // 13 цифр
      expect(KgValidators.isValidInn('123456789012345'), isFalse); // 15 цифр
      expect(KgValidators.isValidInn('3234567890123x'), isFalse); // буква
      expect(KgValidators.isValidInn('32345678901234'), isFalse); // первая 3
      expect(KgValidators.isValidInn(''), isFalse);
    });
  });

  group('KgValidators.isValidPhone', () {
    test('валидные номера КР в E.164', () {
      expect(KgValidators.isValidPhone('+996700123456'), isTrue); // мобильный
      expect(KgValidators.isValidPhone('+996555123456'), isTrue);
      expect(KgValidators.isValidPhone('+996912123456'), isTrue);
      expect(KgValidators.isValidPhone('+996312123456'), isTrue); // Бишкек
    });

    test('невалидные: без кода страны, пробелы, длина, чужой префикс', () {
      expect(KgValidators.isValidPhone('0700123456'), isFalse);
      expect(
        KgValidators.isValidPhone('+996 700 123456'),
        isFalse,
      ); // формат строгий
      expect(KgValidators.isValidPhone('+99670012345'), isFalse); // 8 цифр
      expect(KgValidators.isValidPhone('+9967001234567'), isFalse); // 10 цифр
      expect(
        KgValidators.isValidPhone('+996100123456'),
        isFalse,
      ); // нет префикса 1xx
      expect(KgValidators.isValidPhone('+7700123456'), isFalse);
    });
  });
}
