import 'package:equatable/equatable.dart';
import 'package:foundation/foundation.dart';

/// VO PinCode: инвариант PIN — невалидное состояние непредставимо (эталон §12.5).
///
/// Правила: ровно [length] цифр; тривиальные комбинации отклоняются —
/// все цифры одинаковые («1111») и строгие последовательности («1234»,
/// «4321»). Длина 4 — решение владельца (ADR-013); пространство 10^4
/// компенсируется прогрессивным локаутом репозитория и hardware-backed
/// хранением верификатора — VO отвечает только за форму.
final class PinCode with Equatable {
  const PinCode._(this.value);

  /// Единственный способ получить PinCode — пройти валидацию.
  /// Коды отказа: `pin_format` (не [length] цифр) · `pin_trivial` (слабая комбинация).
  static Result<PinCode> create(String raw) {
    if (raw.length != length || !_digitsOnly.hasMatch(raw)) {
      return const Left(ValidationFailure(field: 'pin', code: 'pin_format'));
    }
    if (_isTrivial(raw)) {
      return const Left(ValidationFailure(field: 'pin', code: 'pin_trivial'));
    }
    return Right(PinCode._(raw));
  }

  static const int length = 4;

  static final _digitsOnly = RegExp(r'^\d+$');

  /// Секрет. Наружу — только в KDF data-слоя; в логи/состояния не попадает.
  final String value;

  static bool _isTrivial(String raw) {
    final codes = raw.codeUnits;
    final allSame = codes.every((c) => c == codes.first);
    return allSame || _isSequential(codes, 1) || _isSequential(codes, -1);
  }

  static bool _isSequential(List<int> codes, int step) {
    for (var i = 1; i < codes.length; i++) {
      if (codes[i] - codes[i - 1] != step) return false;
    }
    return true;
  }

  @override
  List<Object?> get props => [value];

  /// Секрет никогда не печатается — ни в логах Bloc, ни в крэшах (эталон §15).
  @override
  String toString() => 'PinCode(******)';
}
