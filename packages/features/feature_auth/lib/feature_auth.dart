/// Фича авторизации: локальный замок PIN + биометрия (ADR-013);
/// вход через гос-SSO и сессия добавятся своим срезом.
///
/// Barrel (эталон §12.1): наружу — страницы, маршруты, DI-модуль, нужные
/// entities и стрим статуса замка (use cases для guard-wiring приложений).
/// `data/*` и блоки НЕ экспортируются — внутренности недоступны физически.
library;

// DI: приложение подключает AuthPackageModule после CorePackageModule
// в @InjectableInit(externalPackageModulesBefore:) с env dev/staging/prod
// (dev подменяет реализацию замка на mock).
export 'src/di/auth_module.module.dart';
// Домен, нужный wiring-у приложений: статус замка для guard-а,
// биометрические возможности для настроек, доменные отказы для текстов.
export 'src/domain/entities/biometric_support.dart';
export 'src/domain/entities/lock_status.dart';
export 'src/domain/failures/auth_failure.dart';
export 'src/domain/usecases/lock_app.dart';
export 'src/domain/usecases/watch_lock_status.dart';
export 'src/domain/value_objects/pin_code.dart';
// Экраны и микро-роутер: приложение мержит `...AuthRouter().routes`.
export 'src/presentation/page/lock_page.dart';
export 'src/presentation/page/pin_setup_page.dart';
export 'src/routes/auth_routes.dart';
