import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:foundation/foundation.dart';

import 'package:networking/src/interceptors/auth_interceptor.dart';
import 'package:networking/src/interceptors/connectivity_interceptor.dart';
import 'package:networking/src/interceptors/logging_interceptor.dart';
import 'package:networking/src/interceptors/refresh_interceptor.dart';
import 'package:networking/src/interceptors/retry_interceptor.dart';

/// Единственная фабрика HTTP-клиента (эталон §7.1): здесь и только здесь
/// собирается конвейер `connectivity → auth → refresh → retry → logging`.
/// НИ ОДНОГО URL внутри: baseUrl и пины приносит приложение (a-network).
abstract final class DioFactory {
  static Dio create({
    required Env env,
    required String baseUrl,
    ConnectivityChecker? connectivity,
    Future<String?> Function()? accessToken,
    Future<bool> Function()? refreshSession,
    Future<void> Function()? onSessionExpired,
    AppLogger? logger,
    List<String> certificatePinsSha256 = const [],
    Duration connectTimeout = const Duration(seconds: 15),
    Duration receiveTimeout = const Duration(seconds: 20),
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        headers: {'Accept': 'application/json'},
      ),
    );

    // Certificate pinning (MASVS-NETWORK-2): Android NSC на Dart-сокеты не
    // действует — проверка только здесь. Пины обязаны включать backup (§15).
    if (certificatePinsSha256.isNotEmpty) {
      _applyPinning(dio, certificatePinsSha256);
    } else if (env.isProd) {
      throw StateError('prod без certificate pinning запрещён (§15)');
    }

    dio.interceptors.addAll([
      if (connectivity != null) ConnectivityInterceptor(connectivity),
      if (accessToken != null) AuthInterceptor(accessToken),
      if (refreshSession != null && onSessionExpired != null)
        RefreshInterceptor(
          dio: () => dio,
          refreshSession: refreshSession,
          onSessionExpired: onSessionExpired,
        ),
      RetryInterceptor(dio: () => dio),
      // В prod лог-интерсептор не добавляется вовсе: тел запросов в логах нет.
      if (!env.isProd && logger != null) LoggingInterceptor(logger),
    ]);

    return dio;
  }

  /// Пин — SHA-256 от DER сертификата (лист или intermediate как backup).
  static void _applyPinning(Dio dio, List<String> pins) {
    final normalized = {
      for (final p in pins) p.toLowerCase().replaceAll(':', ''),
    };
    dio.httpClientAdapter = IOHttpClientAdapter(
      validateCertificate: (cert, host, port) {
        if (cert == null) return false;
        final fingerprint = sha256.convert(cert.der).toString();
        return normalized.contains(fingerprint);
      },
    );
  }
}
