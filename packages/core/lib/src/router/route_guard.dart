import 'package:auto_route/auto_route.dart';

/// Снимок сессии для guard-ов. Реализацию подаёт feature_auth через wiring —
/// core о фиче не знает (анти-цикл, эталон §10.4).
abstract interface class SessionState {
  bool get isAuthenticated;

  /// Роли пользователя («citizen», «doctor», «ministry_staff»).
  Set<String> get roles;
}

/// Нет сессии → редирект на экран входа. Смену статуса на лету обеспечивает
/// `reevaluateListenable` роутера (стрим AuthBloc), а не сам guard.
final class AuthGuard extends AutoRouteGuard {
  AuthGuard({required this.session, required this.loginRoute});

  final SessionState Function() session;
  final PageRouteInfo loginRoute;

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    if (session().isAuthenticated) {
      resolver.next();
    } else {
      resolver.redirectUntil(loginRoute);
    }
  }
}

/// Чужая роль → экран «нет доступа». Клиентская проверка — UX;
/// настоящая защита — обязательная серверная (THREAT_MODEL §2).
final class RoleGuard extends AutoRouteGuard {
  RoleGuard({
    required this.session,
    required this.requiredRole,
    required this.forbiddenRoute,
  });

  final SessionState Function() session;
  final String requiredRole;
  final PageRouteInfo forbiddenRoute;

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    if (session().roles.contains(requiredRole)) {
      resolver.next();
    } else {
      resolver.redirectUntil(forbiddenRoute);
    }
  }
}
