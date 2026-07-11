import 'package:dio/dio.dart';

/// Подстановка Bearer-токена — одно место, а не «каждый запрос сам».
/// Токен приходит колбэком из feature_auth (access живёт только в памяти, §15).
final class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._accessToken);

  final Future<String?> Function() _accessToken;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _accessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}
