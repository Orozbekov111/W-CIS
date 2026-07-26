/// Валидация внешних входов (push payload, app links) — MASVS-PLATFORM:
/// наружу отдаётся только путь из белого списка фич, инъекция маршрута невозможна.
/// Белый список подаёт приложение (пути — собственность его фич).
final class DeeplinkParser {
  const DeeplinkParser({required this.allowedPathPrefixes});

  /// Префиксы вида `/appointments`, `/records` — из routes подключённых фич.
  final Set<String> allowedPathPrefixes;

  /// Возвращает location для роутера или null, если URI не прошёл проверку.
  String? parse(Uri uri) {
    final path = uri.path;
    // `..` отсекаем ДО белого списка: путь вида `/appointments/../admin`
    // проходит по префиксу, но после нормализации увёл бы за пределы фичи.
    if (!path.startsWith('/') || path.contains('..')) return null;

    final allowed = allowedPathPrefixes.any(
      (prefix) => path == prefix || path.startsWith('$prefix/'),
    );
    if (!allowed) return null;

    return uri.hasQuery ? '$path?${uri.query}' : path;
  }
}
