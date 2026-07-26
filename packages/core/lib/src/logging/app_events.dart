import 'package:core/src/logging/app_logger_impl.dart';
import 'package:foundation/foundation.dart';

/// Семантический слой логирования (ADR-012, решение владельца — отдельным
/// слоем поверх): доменные события с единым префиксом-категорией `[Category]`.
///
/// Живёт в core (не в foundation), чтобы интерфейс [AppLogger] оставался
/// МИНИМАЛЬНЫМ и чистым (4 метода) и не связывался с конкретными доменами
/// (auth/security). Уровень лога и безопасный payload выбирает сам метод —
/// прикладной код не думает про уровень и НИКОГДА не передаёт сюда
/// PIN/пароль/PHI (кладём `attemptsRemaining`, но не сам PIN).
///
/// Расширение объявлено на [AppLogger] (интерфейс), поэтому доступно и фичам
/// (features → core), и приложениям. Зелёный `success` доступен, только когда
/// под интерфейсом настоящий [TalkerAppLogger]; для моков/тестов деградирует
/// в `info` без падения.
extension AppLoggerEvents on AppLogger {
  // ── Startup ─────────────────────────────────────────────────────────────
  void startup(String step, [Map<String, Object?>? data]) =>
      info(_fmt('[Startup] $step', data));

  // ── Session ─────────────────────────────────────────────────────────────
  void sessionStarted(String userId) =>
      _success('[Session] started', {'userId': userId});
  void sessionStopped() => info('[Session] stopped');
  void sessionPaused() => info('[Session] paused');
  void sessionResumed() => info('[Session] resumed');
  void sessionTimeout() => warning('[Session] timeout');

  // ── Auth ────────────────────────────────────────────────────────────────
  void authLogout({String? userId, String? reason}) =>
      info(_fmt('[Auth] logout', {'userId': userId, 'reason': reason}));
  void authForceLogout(String reason) =>
      warning(_fmt('[Auth] force logout', {'reason': reason}));

  // ── Security ────────────────────────────────────────────────────────────
  void securityPinAttempt({required bool isSuccess, int? attemptsRemaining}) {
    if (isSuccess) {
      _success('[Security] pin ok');
    } else {
      warning(_fmt('[Security] pin failed', {
        'attemptsRemaining': attemptsRemaining,
      }));
    }
  }

  void securityBiometric({required bool isSuccess}) => isSuccess
      ? _success('[Security] biometric ok')
      : warning('[Security] biometric failed');

  void securityLockout(Duration until) =>
      warning(_fmt('[Security] lockout', {'seconds': until.inSeconds}));

  /// root/jailbreak/подмена бинаря — максимальный уровень (§7 инвариант 7).
  void securityTamperDetected(String kind) => error('[Security] TAMPER: $kind');

  // ── helpers (private extension members) ──────────────────────────────────
  void _success(String message, [Map<String, Object?>? data]) {
    final self = this;
    final text = _fmt(message, data);
    if (self is TalkerAppLogger) {
      self.success(text);
    } else {
      info(text);
    }
  }

  String _fmt(String message, Map<String, Object?>? data) {
    if (data == null) return message;
    final parts = data.entries
        .where((e) => e.value != null)
        .map((e) => '${e.key}=${e.value}');
    return parts.isEmpty ? message : '$message | ${parts.join(', ')}';
  }
}
