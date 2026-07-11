import 'package:foundation/src/typedefs/typedefs.dart';

/// Один бизнес-сценарий = один класс с единственным `call` (эталон §6.4).
/// Имя класса — глагол: список usecases читается как оглавление возможностей фичи.
abstract interface class UseCase<T, P> {
  ResultFuture<T> call(P params);
}

/// Сценарий-подписка: реактивное чтение (офлайн-списки из watch()-стримов).
abstract interface class StreamUseCase<T, P> {
  Stream<T> call(P params);
}

/// Маркер «у сценария нет параметров».
final class NoParams {
  const NoParams();
}
