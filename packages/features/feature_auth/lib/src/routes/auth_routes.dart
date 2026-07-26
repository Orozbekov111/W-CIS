import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:feature_auth/src/presentation/page/lock_page.dart';
import 'package:feature_auth/src/presentation/page/pin_setup_page.dart';

part 'auth_routes.gr.dart';

/// Пути — собственность фичи (эталон §12.3): диплинки проектируются здесь.
abstract final class AuthPaths {
  static const String lock = '/lock';
  static const String pinSetup = '/pin-setup';
}

/// Микро-роутер фичи (ADR-011): приложение мержит `...AuthRouter().routes`
/// в свой корневой @AutoRouterConfig. Экраны SSO-входа добавятся своим срезом.
@AutoRouterConfig()
class AuthRouter extends RootStackRouter implements FeatureRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: LockRoute.page, path: AuthPaths.lock),
    AutoRoute(page: PinSetupRoute.page, path: AuthPaths.pinSetup),
  ];
}
