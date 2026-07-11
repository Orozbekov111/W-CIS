import 'package:injectable/injectable.dart';

/// Micro-package DI ядра (официальный паттерн injectable, эталон §10.4).
/// Генерирует `CorePackageModule`; приложение подключает его в своём
/// `@InjectableInit(externalPackageModulesBefore: [ExternalModule(CorePackageModule), ...фичи])`.
///
/// Контракт с приложением: ДО init в GetIt уже зарегистрирован `Env`
/// (bootstrap: `getIt.registerSingleton<Env>(config.env)`) — от него зависят
/// логгер и будущие провайдеры. Dio собирает само приложение (эталон §11.3,
/// `a-network`): baseUrl и пины — вариативность приложения, не ядра.
@InjectableInit.microPackage()
void initCoreMicroPackage() {}
