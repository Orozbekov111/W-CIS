import 'package:equatable/equatable.dart';

/// Вид биометрии — только для текста/иконки UI. Решение «можно ли биометрией»
/// принимается по [BiometricSupport.available], а не по конкретному виду:
/// официальная рекомендация local_auth — не завязываться на тип (ADR-013).
enum BiometricKind { face, fingerprint, iris }

/// Снимок биометрических возможностей устройства + выбор пользователя.
/// Plain Dart + Equatable, без fromJson (инвариант §4 п.3).
final class BiometricSupport with Equatable {
  const BiometricSupport({
    required this.available,
    required this.enabled,
    this.kinds = const {},
  });

  /// Устройство поддерживает биометрию и она зарегистрирована
  /// (Face ID без отпечатка, отпечаток без Face ID — не важно).
  final bool available;

  /// Пользователь включил вход по биометрии в этом приложении (opt-in).
  final bool enabled;

  /// Зарегистрированные виды — для иконки и подписи кнопки.
  final Set<BiometricKind> kinds;

  /// Что показать на кнопке: приоритет лицу — на устройствах с Face ID
  /// отпечатка обычно нет, обратное тоже верно.
  BiometricKind? get primaryKind => kinds.contains(BiometricKind.face)
      ? BiometricKind.face
      : kinds.isNotEmpty
      ? kinds.first
      : null;

  @override
  List<Object?> get props => [available, enabled, kinds];
}
