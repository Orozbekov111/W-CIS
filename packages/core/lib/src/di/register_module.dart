import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:core/src/logging/app_logger_impl.dart';
import 'package:database/database.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:foundation/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// Провайдеры общей инфраструктуры: время, secure storage, логгер, шифрованная БД.
@module
abstract class RegisterModule {
  @lazySingleton
  Clock get clock => const SystemClock();

  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  @lazySingleton
  AppLogger logger(Env env) => MaskingConsoleLogger(env: env);

  /// БД открывается один раз на старте (@preResolve): ключ AES-256 генерируется
  /// на устройстве при первом запуске и живёт только в Keystore/Keychain (ADR-008).
  @preResolve
  @lazySingleton
  Future<AppDatabase> appDatabase(FlutterSecureStorage storage) async {
    const keyName = 'medhealth_db_key_v1';
    var key = await storage.read(key: keyName);
    if (key == null) {
      key = _generateKey();
      await storage.write(key: keyName, value: key);
    }
    final dir = await getApplicationSupportDirectory();
    return AppDatabase.encrypted(
      file: File('${dir.path}/medhealth.db'),
      cipherKey: key,
    );
  }

  /// 32 криптослучайных байта → base64url (без падёжных символов для PRAGMA).
  static String _generateKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }
}
