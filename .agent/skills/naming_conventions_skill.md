---
description: Соглашения по именованию классов, методов, переменных, файлов и расширений.
---
# Паттерн: Naming Conventions

## 1. Описание и назначение
Этот скилл описывает строгие соглашения по именованию, принятые в проекте. Единый нейминг делает код самодокументируемым: читая имя, сразу понятно — что это, зачем и на каком слое живёт.

## 2. Строгие правила (Constraints)

### Классы
- **ПРАВИЛО:** Имена — существительные, описывающие роль. Суффикс отражает слой:

| Слой | Суффикс | Пример |
|---|---|---|
| Domain — интерфейс | `Repository` | `AuthRepository`, `UserRepository` |
| Data — реализация | `RepositoryImpl` | `AuthRepositoryImpl` |
| Data — источник данных | `RemoteDataSource` | `AuthRemoteDataSource`, `IssueRemoteDataSource` |
| Data — DTO | `Model` | `UserModel`, `IssueModel` |
| Domain — сущность | `Entity` | `UserEntity`, `IssueEntity` |
| Domain — ошибки | `Failure` / `Exception` | `AuthFailure`, `ServerException` |
| Presentation — экран | `Screen` | `LoginScreen`, `SettingsScreen` |
| Presentation — BLoC | `Bloc` | `AuthBloc`, `UserBloc` |
| BLoC Events (base) | `Event` | `AuthEvent`, `UserEvent` |
| BLoC States (base) | `State` | `AuthState`, `UserState` |
| Сервис | `Service` | `AuthStatusService` |
| Extension-маппер | `[Source]Mapper` | `FirebaseUserMapper`, `IssueModelMapper`, `DocumentSnapshotMapper` |

- **ЗАПРЕЩЕНО:** Использовать префикс `I` у интерфейсов (`IAuthRepository` → неправильно).
- **ЗАПРЕЩЕНО:** Называть экраны `*Page` или `*View` — только `*Screen`.

### Events (BLoC)
- **ПРАВИЛО:** Конкретные события — **глаголы-команды** без суффикса `Event`.

```dart
// ✅ Правильно:
class Login extends AuthEvent {}
class Register extends AuthEvent {}
class Initialize extends UserEvent {}
class Logout extends UserEvent {}

// ❌ Не правильно:
class LoginEvent extends AuthEvent {}
class OnLogoutPressed extends UserEvent {}
```

### Методы и функции
- **ПРАВИЛО:** Глаголы, описывающие действие. DataSource — глаголы получения данных (`fetch`, `create`). Repository — команды (`login`, `register`, `logout`, `getUser`).

```dart
// DataSource
Future<List<IssueModel>> fetchIssues() async { ... }
Future<IssueModel> createIssue(IssueEntity issue) async { ... }

// Repository
Future<Either<Failure, UserEntity>> login({...});
Future<Either<Failure, UserEntity?>> getUser();
Future<Either<Failure, void>> logout();
```

### Extension-методы (маппинг)
- **ПРАВИЛО:** Метод маппинга в Entity всегда называется `.toEntity()`. Маппинг в Model — `.toModel()`. Маппинг в Map для БД — `.toFirestore()`.

```dart
extension FirebaseUserMapper on User {
  UserModel toModel() => UserModel(...);
}

extension UserModelMapper on UserModel {
  UserEntity toEntity() => UserEntity(...);
}

extension IssueModelMapper on IssueModel {
  IssueEntity toEntity() => IssueEntity(...);
  Map<String, dynamic> toFirestore() => { 'title': title, ... };
}
```

### Переменные и свойства
- **ПРАВИЛО:** Зависимости, внедрённые через конструктор, — **приватные** с префиксом `_`.
- **ПРАВИЛО:** Приватные константы класса — `_lowerCamelCase`.

```dart
class IssueRemoteDataSource {
  final FirebaseFirestore _firestore;          // ✅ приватная зависимость
  static const _issuesCollection = 'issues';  // ✅ приватная константа

  IssueRemoteDataSource({required FirebaseFirestore firestore})
      : _firestore = firestore;
}

class AuthRepositoryImpl with SafeCallMixin, FirebaseErrorMapper {
  final AuthRemoteDataSource _dataSource;     // ✅ приватная зависимость
}
```

- **ЗАПРЕЩЕНО:** Публичные изменяемые поля у DataSource/Repository/BLoC. Геттеры состояния (`currentUser`) — тоже под запретом.

### Файлы
- **ПРАВИЛО:** `snake_case` для всех файлов.

| Файл | Пример |
|---|---|
| BLoC | `auth_bloc.dart`, `user_bloc.dart` |
| Events (part) | `auth_event.dart`, `user_event.dart` |
| States (part) | `auth_state.dart`, `user_state.dart` |
| Repository interface | `auth_repository.dart`, `user_repository.dart` |
| Repository impl | `auth_repository_impl.dart` |
| DataSource | `auth_remote_data_source.dart` |
| Model (DTO) | `user_model.dart`, `issue_model.dart` |
| Entity | `user_entity.dart`, `issue_entity.dart` |
| Mapper | `user_mapper.dart`, `issue_mapper.dart` |
| Screen | `login_screen.dart`, `settings_screen.dart` |

## 3. Эталонный код (Reference Implementation)

Полный пример нейминга в слое `data` на основе фичи `issues_map`:

```dart
// issue_remote_data_source.dart
class IssueRemoteDataSource {
  final FirebaseFirestore _firestore;
  static const _issuesCollection = 'issues';

  IssueRemoteDataSource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  Future<List<IssueModel>> fetchIssues() async { ... }
  Future<IssueModel> createIssue(IssueEntity issue) async { ... }
}

// issue_mapper.dart
extension DocumentSnapshotMapper on DocumentSnapshot {
  IssueModel toIssueModel() { ... }         // Специфичный маппер для Firestore
}

extension IssueModelMapper on IssueModel {
  IssueEntity toEntity() => IssueEntity(...);
  Map<String, dynamic> toFirestore() => { ... };
}
```

## 4. Пример использования (Usage Example)
На уровне `RepositoryImpl` цепочка нейминга от источника до доменного слоя:
```dart
class AuthRepositoryImpl with SafeCallMixin, FirebaseErrorMapper implements AuthRepository {
  final AuthRemoteDataSource _dataSource;   // _приватная зависимость

  @override
  Future<Either<Failure, UserEntity>> login({...}) {
    return safeCall(() async {
      final model = await _dataSource.login(...);  // DataSource возвращает Model
      return model.toEntity();                      // .toEntity() — всегда так
    });
  }
}
```

## 5. Инструкция для ИИ (How to apply)
1. Класс → суффикс по таблице выше (Repository, Impl, DataSource, Model, Entity, Screen, Bloc...).
2. Events → глаголы без суффикса `Event`: `Login`, `Logout`, `Initialize`, `Load[Feature]`.
3. Зависимости в конструкторе → всегда `final _name`.
4. Маппинг DTO → Entity → всегда через extension с методом `.toEntity()`.
5. Файлы → `snake_case`, имя файла = имя основного класса в нём.
