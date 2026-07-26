import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:networking/networking.dart';
import 'package:test/test.dart';

class _MockDio extends Mock implements Dio {}

class _MockHandler extends Mock implements ErrorInterceptorHandler {}

void main() {
  late _MockDio dio;
  late int refreshCalls;
  late int logoutCalls;
  late bool refreshResult;
  late RefreshInterceptor interceptor;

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
    refreshCalls = 0;
    logoutCalls = 0;
    refreshResult = true;
    interceptor = RefreshInterceptor(
      dio: () => dio,
      refreshSession: () async {
        refreshCalls++;
        return refreshResult;
      },
      onSessionExpired: () async => logoutCalls++,
    );
  });

  /// Запрос «отправлен» через интерсептор: получает поколение токена.
  RequestOptions sentRequest() {
    final options = RequestOptions(path: '/data');
    interceptor.onRequest(options, RequestInterceptorHandler());
    return options;
  }

  DioException unauthorized(RequestOptions options) => DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: 401),
  );

  test(
    'пять 401 одного поколения → ровно ОДИН refresh, все повторены',
    () async {
      final requests = List.generate(5, (_) => sentRequest());
      when(() => dio.fetch<Object?>(any())).thenAnswer(
        (i) async => Response(
          requestOptions: i.positionalArguments.first as RequestOptions,
          statusCode: 200,
        ),
      );

      // QueuedInterceptor в бою сериализует; здесь воспроизводим ту же очередь.
      for (final options in requests) {
        final handler = _MockHandler();
        await interceptor.onError(unauthorized(options), handler);
        verify(() => handler.resolve(any())).called(1);
      }

      expect(refreshCalls, 1);
      expect(logoutCalls, 0);
      verify(() => dio.fetch<Object?>(any())).called(5);
    },
  );

  test(
    'после refresh поколение выросло — повтор идёт без нового refresh',
    () async {
      when(() => dio.fetch<Object?>(any())).thenAnswer(
        (i) async => Response(
          requestOptions: i.positionalArguments.first as RequestOptions,
          statusCode: 200,
        ),
      );

      await interceptor.onError(unauthorized(sentRequest()), _MockHandler());
      expect(refreshCalls, 1);

      // Новый запрос уже нового поколения тоже получил 401 → это НОВЫЙ refresh.
      await interceptor.onError(unauthorized(sentRequest()), _MockHandler());
      expect(refreshCalls, 2);
    },
  );

  test('refresh не удался → глобальный logout, ошибка уходит дальше', () async {
    refreshResult = false;
    final handler = _MockHandler();

    await interceptor.onError(unauthorized(sentRequest()), handler);

    expect(logoutCalls, 1);
    verify(() => handler.next(any())).called(1);
    verifyNever(() => dio.fetch<Object?>(any()));
  });

  test(
    'провал refresh: вся очередь 401 → ОДИН logout, без повторных refresh',
    () async {
      refreshResult = false;
      final requests = List.generate(3, (_) => sentRequest());

      for (final options in requests) {
        final handler = _MockHandler();
        await interceptor.onError(unauthorized(options), handler);
        verify(() => handler.next(any())).called(1);
      }

      expect(refreshCalls, 1);
      expect(logoutCalls, 1);
      verifyNever(() => dio.fetch<Object?>(any()));
    },
  );

  test(
    'после провала refresh новые запросы (ре-логин) снова умеют refresh',
    () async {
      refreshResult = false;
      await interceptor.onError(unauthorized(sentRequest()), _MockHandler());
      expect(logoutCalls, 1);

      // Пользователь вошёл заново: свежий запрос получает ЖИВОЕ поколение —
      // «мёртвое» похоронено вместе с провалом, refresh снова работает.
      refreshResult = true;
      when(() => dio.fetch<Object?>(any())).thenAnswer(
        (i) async => Response(
          requestOptions: i.positionalArguments.first as RequestOptions,
          statusCode: 200,
        ),
      );
      final handler = _MockHandler();
      await interceptor.onError(unauthorized(sentRequest()), handler);

      expect(refreshCalls, 2);
      verify(() => handler.resolve(any())).called(1);
    },
  );

  test(
    'второй 401 уже повторённого запроса → ошибка дальше, цикла refresh нет',
    () async {
      when(() => dio.fetch<Object?>(any())).thenAnswer(
        (i) async => Response(
          requestOptions: i.positionalArguments.first as RequestOptions,
          statusCode: 200,
        ),
      );
      final options = sentRequest();
      await interceptor.onError(unauthorized(options), _MockHandler());
      expect(refreshCalls, 1);

      // Отозванный доступ при живом refresh-эндпоинте: повторённый запрос
      // снова 401 — уходит с ошибкой, а не в бесконечный refresh→повтор.
      final handler = _MockHandler();
      await interceptor.onError(unauthorized(options), handler);

      expect(refreshCalls, 1);
      verify(() => handler.next(any())).called(1);
      verify(() => dio.fetch<Object?>(any())).called(1);
    },
  );

  test('не-401 проходит мимо: refresh не дёргается', () async {
    final options = sentRequest();
    final serverError = DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: options, statusCode: 500),
    );
    final handler = _MockHandler();

    await interceptor.onError(serverError, handler);

    expect(refreshCalls, 0);
    verify(() => handler.next(serverError)).called(1);
  });
}
