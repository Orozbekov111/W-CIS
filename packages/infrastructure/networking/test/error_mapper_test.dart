import 'dart:io';

import 'package:dio/dio.dart';
import 'package:foundation/foundation.dart';
import 'package:networking/networking.dart';
import 'package:test/test.dart';

void main() {
  final options = RequestOptions(path: '/x');

  DioException byType(DioExceptionType type, {Object? error}) =>
      DioException(requestOptions: options, type: type, error: error);

  DioException byStatus(int status, [Object? body]) => DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );

  group('транспортные сбои → NetworkException', () {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.connectionError,
      DioExceptionType.badCertificate,
      DioExceptionType.cancel,
    ]) {
      test(type.name, () {
        expect(mapDioException(byType(type)), isA<NetworkException>());
      });
    }

    test('unknown с SocketException — тоже сеть', () {
      final e = byType(
        DioExceptionType.unknown,
        error: const SocketException('down'),
      );
      expect(mapDioException(e), isA<NetworkException>());
    });

    test('unknown без сокет-причины — ServerException', () {
      expect(
        mapDioException(byType(DioExceptionType.unknown)),
        isA<ServerException>(),
      );
    });
  });

  group('HTTP-статусы', () {
    test('401 → AuthException, 403 → PermissionException', () {
      expect(mapDioException(byStatus(401)), isA<AuthException>());
      expect(mapDioException(byStatus(403)), isA<PermissionException>());
    });

    test('409 → ConflictException, 500 → ServerException со статусом', () {
      expect(mapDioException(byStatus(409)), isA<ConflictException>());
      final server = mapDioException(byStatus(500));
      expect(server, isA<ServerException>());
      expect((server as ServerException).statusCode, 500);
    });
  });

  group('машиночитаемая валидация (контракт §14)', () {
    test('422 с {code, field} → ValidationException', () {
      final e = mapDioException(
        byStatus(422, {'code': 'slot_taken', 'field': 'slotTime'}),
      );
      expect(e, isA<ValidationException>());
      e as ValidationException;
      expect(e.code, 'slot_taken');
      expect(e.field, 'slotTime');
    });

    test('400 с errors[0] → ValidationException', () {
      final e = mapDioException(
        byStatus(400, {
          'errors': [
            {'code': 'required', 'field': 'policyNumber'},
          ],
        }),
      );
      expect(e, isA<ValidationException>());
    });

    test('422 без machine-readable тела → честный ServerException', () {
      expect(
        mapDioException(byStatus(422, 'oops')),
        isA<ServerException>(),
      );
    });
  });

  test('перевод в Failure зеркален (toFailure)', () {
    expect(mapDioException(byStatus(401)).toFailure(), const AuthFailure());
    expect(
      mapDioException(byType(DioExceptionType.connectionError)).toFailure(),
      const NetworkFailure(),
    );
  });
}
