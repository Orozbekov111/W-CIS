import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

/// Диплинки — внешний ввод (MASVS-PLATFORM): всё вне белого списка отклоняется.
void main() {
  const parser = DeeplinkParser(
    allowedPathPrefixes: {'/appointments', '/records'},
  );

  group('валидные ссылки → location', () {
    test('путь фичи с параметром и query', () {
      final uri = Uri.parse('https://med.example.kg/appointments/42?src=push');
      expect(parser.parse(uri), '/appointments/42?src=push');
    });

    test('корень префикса без хвоста', () {
      expect(parser.parse(Uri.parse('app://x/records')), '/records');
    });
  });

  group('враждебные и битые ссылки → null', () {
    test('путь вне белого списка', () {
      expect(parser.parse(Uri.parse('https://x/admin/users')), isNull);
    });

    test('похожий, но чужой префикс не проходит', () {
      expect(parser.parse(Uri.parse('https://x/appointmentsEvil')), isNull);
    });

    test('обход через .. отклоняется до проверки префиксов', () {
      expect(
        parser.parse(Uri.parse('https://x/appointments/../admin')),
        isNull,
      );
    });

    test('URI без пути', () {
      expect(parser.parse(Uri.parse('mailto:doctor@x.kg')), isNull);
      expect(parser.parse(Uri.parse('https://x')), isNull);
    });
  });
}
