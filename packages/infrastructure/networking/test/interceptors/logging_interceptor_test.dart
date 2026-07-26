import 'package:dio/dio.dart';
import 'package:foundation/foundation.dart';
import 'package:networking/networking.dart';
import 'package:test/test.dart';

/// Записывающий логгер: проверяем СТРОКИ, уходящие в лог, а не вызовы.
final class _RecordingLogger implements AppLogger {
  final messages = <String>[];

  @override
  void debug(String message) => messages.add(message);

  @override
  void info(String message) => messages.add(message);

  @override
  void warning(String message, [Object? error, StackTrace? stackTrace]) =>
      messages.add(message);

  @override
  void error(String message, [Object? error, StackTrace? stackTrace]) =>
      messages.add(message);
}

/// Интерсептор — последний рубеж перед логом: PHI не должен пройти ни в
/// теле, ни в query-строке, ни в FormData (закон зоны, MASVS-STORAGE).
void main() {
  late _RecordingLogger logger;
  late LoggingInterceptor interceptor;

  setUp(() {
    logger = _RecordingLogger();
    interceptor = LoggingInterceptor(logger);
  });

  String dump() => logger.messages.join('\n');

  test('PHI в query-параметрах GET маскируется', () {
    final options = RequestOptions(
      path: '/patients/search',
      queryParameters: {'phone': '+996700123456', 'page': '1'},
    );

    interceptor.onRequest(options, RequestInterceptorHandler());

    expect(dump(), isNot(contains('+996700123456')));
    expect(dump(), contains('page=1'));
  });

  test('ключи в другом регистре/стиле (Name, full_name) тоже маскируются', () {
    final options = RequestOptions(
      path: '/patients',
      data: {'Name': 'Асан', 'full_name': 'Асан Усенов', 'safe': 'x'},
    );

    interceptor.onRequest(options, RequestInterceptorHandler());

    expect(dump(), isNot(contains('Асан')));
    expect(dump(), contains('safe'));
  });

  test('FormData маскируется по полям, файлы — только числом', () {
    final options = RequestOptions(path: '/upload')
      ..data = FormData.fromMap({'diagnosis': 'J06.9', 'kind': 'photo'});

    interceptor.onRequest(options, RequestInterceptorHandler());

    expect(dump(), isNot(contains('J06.9')));
    expect(dump(), contains('kind'));
  });

  test('вложенные структуры тела маскируются рекурсивно', () {
    final options = RequestOptions(
      path: '/visits',
      data: {
        'visit': {
          'complaint': 'жалоба пациента',
          'items': [
            {'prescription': 'рецепт'},
          ],
        },
      },
    );

    interceptor.onRequest(options, RequestInterceptorHandler());

    expect(dump(), isNot(contains('жалоба пациента')));
    expect(dump(), isNot(contains('рецепт')));
  });
}
