import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:networking/networking.dart';
import 'package:test/test.dart';

class _MockDio extends Mock implements Dio {}

class _MockHandler extends Mock implements ErrorInterceptorHandler {}

void main() {
  late _MockDio dio;
  late _MockHandler handler;
  late List<Duration> sleeps;
  late RetryInterceptor interceptor;

  RequestOptions request(String method) =>
      RequestOptions(path: '/list', method: method);

  DioException transientError(RequestOptions options) => DioException(
    requestOptions: options,
    type: DioExceptionType.connectionTimeout,
  );

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: '/'));
    registerFallbackValue(
      DioException(requestOptions: RequestOptions(path: '/')),
    );
    registerFallbackValue(
      Response<dynamic>(requestOptions: RequestOptions(path: '/')),
    );
  });

  setUp(() {
    dio = _MockDio();
    handler = _MockHandler();
    sleeps = [];
    interceptor = RetryInterceptor(
      dio: () => dio,
      baseDelay: const Duration(milliseconds: 100),
      sleep: (d) async => sleeps.add(d),
    );
  });

  test('GET с временным сбоем повторяется и resolve-ится', () async {
    final options = request('GET');
    when(() => dio.fetch<Object?>(any())).thenAnswer(
      (_) async => Response(requestOptions: options, statusCode: 200),
    );

    await interceptor.onError(transientError(options), handler);

    verify(() => dio.fetch<Object?>(options)).called(1);
    verify(() => handler.resolve(any())).called(1);
    expect(options.extra['retry_attempt'], 1);
  });

  test('метод в нижнем регистре тоже ретраится (каноническая форма)', () async {
    final options = request('get');
    when(() => dio.fetch<Object?>(any())).thenAnswer(
      (_) async => Response(requestOptions: options, statusCode: 200),
    );

    await interceptor.onError(transientError(options), handler);

    verify(() => handler.resolve(any())).called(1);
  });

  test('заведомый офлайн (метка connectivity) НЕ ретраится', () async {
    final options = request('GET')
      ..extra[ConnectivityInterceptor.offlineKey] = true;

    await interceptor.onError(
      DioException.connectionError(
        requestOptions: options,
        reason: 'device is offline',
      ),
      handler,
    );

    // Смысл мгновенного fail — сразу отдать репозиторий в офлайн-ветку.
    verifyNever(() => dio.fetch<Object?>(any()));
    verify(() => handler.next(any())).called(1);
    expect(sleeps, isEmpty);
  });

  test('POST НЕ ретраится — мутации защищает outbox, не сеть', () async {
    final options = request('POST');

    await interceptor.onError(transientError(options), handler);

    verifyNever(() => dio.fetch<Object?>(any()));
    verify(() => handler.next(any())).called(1);
  });

  test('4xx не считается временным сбоем', () async {
    final options = request('GET');
    final notFound = DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: options, statusCode: 404),
    );

    await interceptor.onError(notFound, handler);

    verifyNever(() => dio.fetch<Object?>(any()));
    verify(() => handler.next(notFound)).called(1);
  });

  test('потолок попыток: после maxAttempts ошибка уходит дальше', () async {
    final options = request('GET');
    when(() => dio.fetch<Object?>(any())).thenThrow(transientError(options));

    // 1-я и 2-я попытки внутри перехвата, 3-я (attempt=2) уже не ретраится.
    await interceptor.onError(transientError(options), handler);
    await interceptor.onError(transientError(options), handler);
    await interceptor.onError(transientError(options), handler);

    expect(sleeps.length, 2);
    verify(() => handler.next(any())).called(greaterThanOrEqualTo(1));
  });

  test(
    'backoff экспоненциальный с джиттером в [base; 2^n·base + base)',
    () async {
      final first = request('GET');
      when(() => dio.fetch<Object?>(any())).thenAnswer(
        (_) async => Response(requestOptions: first, statusCode: 200),
      );

      await interceptor.onError(transientError(first), handler);
      final second = request('GET')..extra['retry_attempt'] = 1;
      await interceptor.onError(transientError(second), handler);

      expect(sleeps[0].inMilliseconds, inInclusiveRange(100, 199));
      expect(sleeps[1].inMilliseconds, inInclusiveRange(200, 299));
    },
  );
}
