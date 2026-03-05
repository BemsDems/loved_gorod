---
trigger: always_on
---

description: Правила обработки ошибок, использования SafeCallMixin и работы со слоем Data.

# Обработка ошибок и работа со слоем Data

## 1. Правила слоя Data
- **Слой Data (DataSources):** Работает напрямую с Firebase. Возвращает сырые DTO (модели). **ЗАПРЕЩЕНО** ловить ошибки через `try-catch`. Пусть `FirebaseException` летит наверх.
- **Слой Data (RepositoryImpl):** ОБЯЗАН использовать миксины: `with SafeCallMixin, FirebaseErrorMapper`. Вызывает методы DataSource строго внутри `safeCall()` или `safeCallStream()`. Выполняет маппинг DTO -> Entity (`return response.toEntity();`).
- **ЗАПРЕЩЕНО**: RepositoryImpl не должен напрямую зависеть от FirebaseAuth, FirebaseFirestore и других SDK. Только от своего DataSource.

## 2. Эталонный код (Reference Code)
Агент ОБЯЗАН использовать следующие паттерны для обработки исключений. Никаких ручных `try-catch` в репозиториях!

### A. SafeCallMixin (`lib/core/network/safe_call_mixin.dart`)
```dart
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
```

### B. FirebaseErrorMapper (`lib/shared/mappers/firebase_error_mapper.dart`)
```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:loved_gorod/core/error/failure.dart';

mixin FirebaseErrorMapper {
  Failure mapError(Object error) {
    if (error is FirebaseException) {
      return ServerFailure(message: error.message ?? 'Ошибка сервера');
    }
    if (error is Failure) return error;
    return const ServerFailure(message: 'Неизвестная ошибка');
  }
}
```

### C. Эталонный RepositoryImpl
```dart
class IssueRepositoryImpl
    with SafeCallMixin, FirebaseErrorMapper
    implements IssueRepository {
  
  final IssueRemoteDataSource _dataSource;

  IssueRepositoryImpl({required IssueRemoteDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<Either<Failure, List<IssueEntity>>> getIssues() {
    return safeCall(() async {
      final models = await _dataSource.fetchIssues();
      return models.map((model) => model.toEntity()).toList();
    });
  }
}
```