import 'dart:developer' as developer;

import 'package:foundation/foundation.dart';

/// Логгер экосистемы: PII/PHI маскируются ДО записи (MASVS-STORAGE, §15);
/// в prod пишутся только warning+ — debug/info не существуют даже в системном логе.
final class MaskingConsoleLogger implements AppLogger {
  MaskingConsoleLogger({required Env env}) : _verbose = !env.isProd;

  final bool _verbose;

  static final _inn = RegExp(r'\b[12]\d{13}\b');
  static final _phone = RegExp(r'\+996\d{9}\b');
  static final _email = RegExp(r'[\w.+-]+@[\w-]+\.[\w.-]+');

  static String _mask(String message) => message
      .replaceAll(_inn, '⟨ИНН⟩')
      .replaceAll(_phone, '⟨телефон⟩')
      .replaceAll(_email, '⟨email⟩');

  @override
  void debug(String message) {
    if (_verbose) developer.log(_mask(message), level: 500);
  }

  @override
  void info(String message) {
    if (_verbose) developer.log(_mask(message), level: 800);
  }

  @override
  void warning(String message, [Object? error, StackTrace? stackTrace]) {
    developer.log(
      _mask(message),
      level: 900,
      error: error,
      stackTrace: stackTrace,
    );
  }

  @override
  void error(String message, [Object? error, StackTrace? stackTrace]) {
    developer.log(
      _mask(message),
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
