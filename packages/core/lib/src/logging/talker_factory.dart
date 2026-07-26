import 'package:foundation/foundation.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Создаёт ЕДИНСТВЕННЫЙ корневой [Talker] экосистемы (ADR-012).
///
/// Всё поведение управляется окружением одним рубильником (§15, MASVS-STORAGE):
///  • dev/staging — консоль + история в памяти (с потолком) + цвет;
///  • prod        — Talker ВЫКЛЮЧЕН: ни одна строка не печатается и не копится
///    в RAM (нет утечки PHI в дамп/консоль). warning+ в prod уходят мимо
///    Talker — в системный лог, см. `TalkerAppLogger`.
///
/// Не расставляем `if (kDebugMode)` по коду — это единственный глобальный
/// рубильник логов, как рекомендует первоисточник (talker docs, pub.dev).
/// Историю в dev не растим бесконечно: Talker по умолчанию держит потолок
/// `maxHistoryItems` (1000), поэтому его не переопределяем — риск «unbounded
/// history» из отчёта-первоисточника в talker 5.x уже закрыт по умолчанию.
abstract final class TalkerFactory {
  static Talker create(Env env) {
    final verbose = !env.isProd;
    return TalkerFlutter.init(
      settings: TalkerSettings(
        enabled: verbose,
        useConsoleLogs: verbose,
        useHistory: verbose,
      ),
    );
  }
}
