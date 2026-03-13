---
description: Паттерн абстрактных репозиториев Domain-слоя и разделения ответственности между ними.
---
# Паттерн: Domain Layer — Abstract Repositories

## 1. Описание и назначение
Domain-слой содержит только абстрактные интерфейсы репозиториев. Они определяют контракт: что умеет делать фича и что возвращает — без знания об источнике данных. Возвращают `Either<Failure, T>` из `fpdart`.

Ключевое разделение: `AuthRepository` — только команды (вход, регистрация). `UserRepository` — только чтение и управление текущей сессией (getUser, logout).

## 2. Строгие правила (Constraints)
- **ПРАВИЛО:** Репозитории объявляются как `abstract interface class`.
- **ПРАВИЛО:** Все методы возвращают `Future<Either<Failure, T>>`. Репозиторий никогда не кидает исключений.
- **ПРАВИЛО:** `AuthRepository` и `UserRepository` разделены по ответственности. `AuthRepository` — ТОЛЬКО вход/регистрация. `UserRepository` — ТОЛЬКО чтение юзера и выход.
- **ЗАПРЕЩЕНО:** Добавлять методы навигации или стриминга состояния в репозитории.
- **ЗАПРЕЩЕНО:** Добавлять `getUser()` или `logout()` в `AuthRepository` — это зона `UserRepository`.

## 3. Эталонный код (Reference Implementation)
```dart
// auth_repository.dart
import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/failure.dart';
import 'package:loved_gorod/features/user/domain/entity/user_entity.dart';

/// Интерфейс репозитория авторизации.
/// Содержит только команды входа и регистрации.
abstract interface class AuthRepository {
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, UserEntity>> register({
    required String email,
    required String password,
    required String name,
  });
}
```

```dart
// user_repository.dart
import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/failure.dart';
import 'package:loved_gorod/features/user/domain/entity/user_entity.dart';

/// Интерфейс управления текущим пользователем.
/// Отвечает за: получение данных текущего юзера и выход.
/// [AuthRepository] занимается только входом и регистрацией.
abstract interface class UserRepository {
  /// Возвращает текущего пользователя, если авторизован, иначе null.
  Future<Either<Failure, UserEntity?>> getUser();

  /// Выход из аккаунта.
  Future<Either<Failure, void>> logout();
}
```

## 4. Пример использования (Usage Example)
BLoC зависит только от интерфейса — не от реализации:
```dart
class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepository _userRepository; // Интерфейс, не Impl!

  UserBloc({required UserRepository userRepository}) : _userRepository = userRepository, ...
}
```

## 5. Инструкция для ИИ (How to apply)
1. При создании новой фичи: сначала создай `abstract interface class [Feature]Repository` с методами.
2. Каждый метод возвращает `Future<Either<Failure, T>>`.
3. Разделяй репозитории по ответственности (команды отдельно от запросов).
