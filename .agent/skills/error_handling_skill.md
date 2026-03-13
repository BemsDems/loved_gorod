---
description: Иерархия доменных исключений и классов Failure, связь между слоями.
---
# Паттерн: Exceptions & Failure Hierarchy

## 1. Описание и назначение
В проекте существуют два уровня ошибок:
- `Exception` — низкоуровневые исключения из слоя `RepositoryImpl`. Кидаются явно, никогда не перехватываются внутри RepositoryImpl.
- `Failure` — высокоуровневые доменные ошибки. Создаются в `RepositoryImpl` через `FirebaseErrorMapper.mapError()` и возвращаются через `Either<Failure, T>`.

## 2. Строгие правила (Constraints)
- **ПРАВИЛО:** `Exception` кидаются из `RepositoryImpl` и никогда не перехватываются внутри него.
- **ПРАВИЛО:** `Failure` — единственный тип ошибки, который видит Presentation-слой. Всегда передается через `Either<Failure, T>`.
- **ПРАВИЛО:** Для каждой категории ошибки существует своя пара: `AuthException` → `AuthFailure`, `ServerException` → `ServerFailure`, `NetworkException` → `NetworkFailure`, `CacheException` → `CacheFailure`.
- **ЗАПРЕЩЕНО:** Прокидывать `Exception` в BLoC или UI-слой.
- **ЗАПРЕЩЕНО:** Создавать `Failure` напрямую в `RepositoryImpl`.

## 3. Эталонный код (Reference Implementation)

### Exceptions (lib/core/error/exceptions.dart)
```dart
/// Кидается из RepositoryImpl, перехватывается в BLoC через SafeCallMixin.
class ServerException implements Exception {
  final String message;
  const ServerException({required this.message});
  @override
  String toString() => 'ServerException: $message';
}

class CacheException implements Exception {
  final String message;
  const CacheException({required this.message});
}

class AuthException implements Exception {
  final String message;
  const AuthException({required this.message});
}

class NetworkException implements Exception {
  final String message;
  const NetworkException({required this.message});
}
```

### Failure (lib/core/error/failure.dart)
```dart
abstract class Failure {
  final String message;
  const Failure({required this.message});
  @override
  String toString() => '$runtimeType: $message';
}

class ServerFailure extends Failure { const ServerFailure({required super.message}); }
class AuthFailure extends Failure { const AuthFailure({required super.message}); }
class NetworkFailure extends Failure { const NetworkFailure({required super.message}); }
class CacheFailure extends Failure { const CacheFailure({required super.message}); }
class UnknownFailure extends Failure {
  const UnknownFailure({super.message = 'Произошла неизвестная ошибка.'});
}
```

## 4. Пример использования (Usage Example)
В BLoC обрабатываем Failure через `fold`:
```dart
final result = await _authRepository.login(email: email, password: password);
result.fold(
  (failure) => emit(AuthError(message: failure.message)),
  (_) => emit(AuthSuccess()),
);
```

## 5. Инструкция для ИИ (How to apply)
1. При создании нового `RepositoryImpl` — никаких try-catch, бросаем нужный `Exception` (ServerException, AuthException и т.д.).
2. В новом `RepositoryImpl` — используй `with SafeCallMixin, FirebaseErrorMapper`, вызов `RepositoryImpl` оборачивай в `safeCall`.
3. В BLoC всегда обрабатывай `Either` через `.fold((failure) => ..., (data) => ...)`.
