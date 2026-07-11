import 'package:foundation/src/failures/failure.dart';
import 'package:foundation/src/result/either.dart';

/// Сокращения сигнатур контрактов (эталон §6.5): читаются одним взглядом.
typedef Result<T> = Either<Failure, T>;
typedef ResultFuture<T> = Future<Either<Failure, T>>;
typedef ResultVoid = Future<Either<Failure, void>>;
