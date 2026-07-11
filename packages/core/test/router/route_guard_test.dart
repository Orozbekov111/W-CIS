import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockResolver extends Mock implements NavigationResolver {}

class _MockRouter extends Mock implements StackRouter {}

final class _Session implements SessionState {
  const _Session({required this.isAuthenticated, this.roles = const {}});

  @override
  final bool isAuthenticated;

  @override
  final Set<String> roles;
}

void main() {
  const loginRoute = PageRouteInfo('LoginRoute');
  const forbiddenRoute = PageRouteInfo('ForbiddenRoute');

  late _MockResolver resolver;
  late _MockRouter router;

  setUpAll(() {
    registerFallbackValue(loginRoute);
  });

  setUp(() {
    resolver = _MockResolver();
    router = _MockRouter();
    when(
      () => resolver.redirectUntil(any()),
    ).thenAnswer((_) async {});
  });

  group('AuthGuard', () {
    test('авторизованный проходит дальше', () {
      AuthGuard(
        session: () => const _Session(isAuthenticated: true),
        loginRoute: loginRoute,
      ).onNavigation(resolver, router);

      verify(() => resolver.next()).called(1);
      verifyNever(() => resolver.redirectUntil(any()));
    });

    test('без сессии — редирект на вход', () {
      AuthGuard(
        session: () => const _Session(isAuthenticated: false),
        loginRoute: loginRoute,
      ).onNavigation(resolver, router);

      verify(() => resolver.redirectUntil(loginRoute)).called(1);
      verifyNever(() => resolver.next());
    });
  });

  group('RoleGuard', () {
    RoleGuard guard(Set<String> roles) => RoleGuard(
      session: () => _Session(isAuthenticated: true, roles: roles),
      requiredRole: 'doctor',
      forbiddenRoute: forbiddenRoute,
    );

    test('нужная роль есть — проходит', () {
      guard({'doctor'}).onNavigation(resolver, router);
      verify(() => resolver.next()).called(1);
    });

    test('чужая роль — редирект на «нет доступа»', () {
      guard({'citizen'}).onNavigation(resolver, router);
      verify(() => resolver.redirectUntil(forbiddenRoute)).called(1);
      verifyNever(() => resolver.next());
    });
  });
}
