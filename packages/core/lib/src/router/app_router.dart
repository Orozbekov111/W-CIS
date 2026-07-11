import 'package:auto_route/auto_route.dart';

/// Контракт роутинга (auto_route, ADR-011): движок — здесь, сборка — в приложении.
///
/// Каждая фича экспортирует свой микро-роутер (реализацию [FeatureRouter]);
/// приложение объявляет корневой `@AutoRouterConfig`-класс и мержит:
///
/// ```dart
/// @AutoRouterConfig()
/// class CitizenRouter extends RootStackRouter {
///   @override
///   List<AutoRoute> get routes => [
///     ...authRouter.routes,
///     ...appointmentsRouter.routes,
///   ];
/// }
/// // MaterialApp.router(routerConfig: router.config(
/// //   reevaluateListenable: ReevaluateListenable.stream(authStatusStream)))
/// ```
///
/// core не знает ни одного экрана по имени — удаление фичи не ломает роутер.
abstract interface class FeatureRouter {
  /// Маршруты фичи; пути — собственность фичи (диплинки проектируются там).
  List<AutoRoute> get routes;
}
