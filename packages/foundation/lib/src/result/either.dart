import 'package:equatable/equatable.dart';

/// Результат операции без исключений: [Left] — отказ, [Right] — успех.
///
/// Своя реализация (~50 строк) вместо fp-библиотек: ноль внешних зависимостей,
/// исчерпывающий switch по sealed-веткам из коробки (эталон §6.1).
sealed class Either<L, R> {
  const Either();

  bool get isLeft => this is Left<L, R>;
  bool get isRight => this is Right<L, R>;

  /// Сворачивает обе ветки в одно значение — основной способ потребления.
  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) =>
      switch (this) {
        Left(:final value) => onLeft(value),
        Right(:final value) => onRight(value),
      };

  /// Преобразует успех, не трогая отказ. Ветку [Left] пересобираем
  /// (`Left(value)`, а не `this`): фантомный тип успеха меняется `R` → `T`,
  /// поэтому прежний объект по типу не подходит под `Either<L, T>`.
  Either<L, T> map<T>(T Function(R value) transform) => switch (this) {
    Left(:final value) => Left(value),
    Right(:final value) => Right(transform(value)),
  };

  /// Цепочка операций, каждая из которых может отказать.
  Either<L, T> flatMap<T>(Either<L, T> Function(R value) transform) =>
      switch (this) {
        Left(:final value) => Left(value),
        Right(:final value) => transform(value),
      };

  /// Успех либо значение по умолчанию.
  R getOrElse(R Function() fallback) => switch (this) {
    Left() => fallback(),
    Right(:final value) => value,
  };
}

/// Отказ (по конвенции проекта — всегда `Failure`).
final class Left<L, R> extends Either<L, R> with Equatable {
  const Left(this.value);

  final L value;

  @override
  List<Object?> get props => [value];

  @override
  String toString() => 'Left($value)';
}

/// Успех.
final class Right<L, R> extends Either<L, R> with Equatable {
  const Right(this.value);

  final R value;

  @override
  List<Object?> get props => [value];

  @override
  String toString() => 'Right($value)';
}
