import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/failure.dart';

/// Миксин для безопасного выполнения асинхронных операций в RepositoryImpl.
/// Перехватывает все [Exception] и превращает их в `Left<Failure>`.
mixin SafeCallMixin {
  /// Маппит исключение в [Failure]. Должен быть реализован в миксине-маппере или репозитории.
  Failure mapExceptionToFailure(Object exception);

  /// Выполняет [action], возвращая `Right(data)` при успехе,
  /// либо обертку `Left(Failure)` в случае перехвата исключения.
  Future<Either<Failure, T>> safeCall<T>(Future<T> Function() action) async {
    try {
      final result = await action();
      return Right(result);
    } catch (e) {
      // Маппим любую ошибку в Failure, используя FirebaseErrorMapper
      return Left(mapExceptionToFailure(e));
    }
  }

  /// Трансформирует стрим [T] в стрим [Either<Failure, T>],
  /// перехватывая ошибки и превращая их в `Left(Failure)`.
  Stream<Either<Failure, T>> safeCallStream<T>(Stream<T> stream) {
    return stream
        .map<Either<Failure, T>>((data) => Right(data))
        .handleError((Object e) => Left(mapExceptionToFailure(e)));
  }
}
