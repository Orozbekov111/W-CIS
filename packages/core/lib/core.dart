/// Общие механизмы приложений: «движок» — здесь, «сборка» — в apps (эталон §10.4).
library;

export 'src/deeplinks/deeplink_parser.dart';
export 'src/di/injection.dart';
// Генерат injectable (CorePackageModule) — публичная точка подключения DI приложением.
export 'src/di/injection.module.dart';
export 'src/error/error_presenter.dart';
export 'src/error/failure_to_message.dart';
export 'src/l10n/locale_cubit.dart';
export 'src/l10n/localizations_delegate_builder.dart';
export 'src/logging/app_logger_impl.dart';
export 'src/notifications/notifications_service.dart';
export 'src/router/app_router.dart';
export 'src/router/route_guard.dart';
export 'src/theme/theme_cubit.dart';
export 'src/widgets/app_shell.dart';
