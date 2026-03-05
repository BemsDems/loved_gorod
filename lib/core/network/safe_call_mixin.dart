import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/failure.dart';

mixin SafeCallMixin {
  Failure mapError(Object error);

  Future<Either<Failure, T>> safeCall<T>(
    Future<T> Function() action,
  ) async {
    try {
      final data = await action();
      return Right(data);
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Stream<Either<Failure, R>> safeCallStream<T, R>(
    Stream<T> source,
    R Function(T) toEntity,
  ) async* {
    try {
      await for (final dto in source) {
        yield Right(toEntity(dto));
      }
    } catch (e) {
      yield Left(mapError(e));
    }
  }
}