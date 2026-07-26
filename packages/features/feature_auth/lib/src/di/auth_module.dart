import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:foundation/foundation.dart';
import 'package:injectable/injectable.dart';

/// Micro-package DI фичи (официальный паттерн injectable, эталон §12.2).
/// Генерирует `AuthPackageModule` (auth_module.module.dart — экспортируется
/// barrel-ом); приложение подключает его в своём `@InjectableInit(
/// externalPackageModulesBefore: [...])` ПОСЛЕ CorePackageModule
/// (фиче нужны FlutterSecureStorage и Clock из RegisterModule core).
///
/// Внутри фичи: @lazySingleton — datasources, hasher, use cases, repository
/// (impl — env prod/staging, mock — env dev); @injectable (factory!) — блоки:
/// жизнь блока = жизнь страницы (эталон §12.2).
@InjectableInit.microPackage(
  // Приходят из RegisterModule ядра в общий GetIt (контракт подключения выше);
  // для генератора фичи они «внешние» — проверка переносится в рантайм.
  ignoreUnregisteredTypes: [FlutterSecureStorage, Clock],
)
void initFeatureAuthMicroPackage() {}
