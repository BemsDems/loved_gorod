# Архитектурный манифест проекта loved_gorod

1. ## Стек технологий
1. **Внедрение зависимостей** — `get_it` + `injectable`
2. **Архитектура** — Feature-First Clean Architecture + **BLoC**
3. **Обработка ошибок** — Класс `Failure` (через `dartz` или аналог `Either`) + `FirebaseErrorMapper`
4. **Управление состоянием** — `Bloc`
5. **База данных и Сеть** — Firebase Auth / Realtime DB + `SafeCallMixin` (для обертки вызовов)
6. **Логирование** — `Talker` (или кастомный `LoggerMixin`) + `AppBlocObserver`
7. **Навигация** — `auto_route` (или `go_router`)
8. **Локальное хранилище** — `FlutterSecureStorage` / `SharedPreferences`

2. ## Project Structure (Структура проекта)

```text
lib/
├── config/                # Конфигурация: DI (get_it setup), роутинг, переменные окружения
├── core/                  # Базовый абстрактный слой (чистый Dart)
│   ├── constants/         # Глобальные константы: ключи БД, размеры, тайм ауты
│   ├── error/             # Базовые классы обработки ошибок
│   │   ├── failure.dart   # Абстрактный класс Failure и его наследники (ServerFailure, AuthFailure)
│   │   └── exceptions.dart# Кастомные Exception для проброса внутри Data слоя
│   ├── network/           # Сетевые утилиты
│   │   └── safe_call_mixin.dart # Миксин для безопасного вызова Firebase-методов (try catch, логирование)
│   ├── utils/             # Общие утилиты (ValidationMixin, LoggerMixin)
│  
│                      
├── features/              # Модули функциональности (фичи)
│   ├── auth/              # Фича: Авторизация
│   │   ├── domain/        # Entities, Repository Interfaces (возвращают Either<Failure, Type>)
│   │   ├── data/          # Models (DTO), Repository Impl, FirebaseDataSources
│   │   └── presentation/  # UI: BLoC, Pages, Widgets
│   │
│   └── issues_map/        # Фича: Карта и голосования
│       ├── domain/        # Entities, Repository Interfaces (возвращают Either<Failure, Type>)
│       ├── data/          # Models, Repository Impl, FirebaseDataSources
│       └── presentation/  # BLoC, Pages, Widgets
│ 
├── shared/                # Общие Flutter-ресурсы и инфраструктура
│   ├── mappers/           # Общие мапперы
│   │   └── firebase_error_mapper.dart # Маппинг FirebaseAuthException/FirebaseException в Failure
│   ├── services/          # Глобальные сервисы (AuthSessionService)
│   ├── theme/             # Темы, цвета, типографика (ThemeData, TextStyles)
│   └── widgets/           # Переиспользуемые виджеты CustomTextField, Loader, CustomSnackbar
│
└── main.dart              # Точка входа приложения, инициализация Firebase, DI и Talker

3. ## Reference Code (Эталонный код) для обработки ошибок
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

4. ## Dependency Rules (Правила слоев)

### Слой Data (DataSources):

Работает напрямую с Firebase. Возвращает сырые DTO (модели).

ЗАПРЕЩЕНО ловить ошибки через try-catch. Пусть FirebaseException летит наверх.

### Слой Data (RepositoryImpl):

ОБЯЗАН использовать миксины: with SafeCallMixin, FirebaseErrorMapper.

Вызывает методы DataSource строго внутри safeCall() или safeCallStream().

Выполняет маппинг DTO -> Entity (return response.toEntity();).

Пример: class AuthRepositoryImpl with SafeCallMixin, FirebaseErrorMapper implements AuthRepository { ... }

### Слой Domain:

Интерфейсы репозиториев возвращают строго Future<Either<Failure, Entity>> или Stream. Не знает про Firebase и не содержит маппинга.

### Слой Presentation (BLoC):

Инжектит интерфейсы репозиториев напрямую (UseCases удалены из архитектуры).

Делает fold (или match) результата Either для обновления стейта (Right -> Success state, Left -> Error state).

5. Code Style Guide

### Организация нейминга методов, переменных, классов и файлов

| Принцип | Пояснение |
|---------|-----------|
| **Имена отражают намерение** | Название должно сразу объяснять смысл без чтения тела. |
| **Без двусмысленности** | `getData()` → плохо; `fetchActiveCustomers()` → хорошо. |
| **Следуем соглашениям языка** | Классы — существительные (`CustomerRepository`), методы — глаголы (`calculateSalary()`), булевы — `isEmpty`. |
| **Читаемые и произносимые** | Избегаем непонятных аббревиатур, гораздо лучше customerAccountBalance, чем cabBal, даже если первое длиннее. | 
| **Поиск и контекст** | Длинное, но понятное имя легче найти. |
| **Минимум шума** | Убираем лишние суффиксы (`Data`, `Manager`). |
| **Масштаб → длина имени** | Локальные переменные могут быть короче (например, elapsedTime), но публичные и глобальные требуют более подробного описания. | -
| **Без «магических» чисел/строк** | `status == USER_NOT_FOUND` вместо `status == 5`. |
| **Переименование — норм** | Если имя устарело — меняйте. | - 
| **Комментарии — крайняя мера** | Если без комментария не разобраться, сначала попробуйте подобрать лучшее имя. Комментарии должны лишь дополнять, а не оправдывать плохие имена. | -

### Формат TODO
TODO-комментарии — это временные заметки о том, что в коде нужно доделать или улучшить. Их стоит оформлять так, чтобы они легко находились и сразу давали контекст:

```dart
// TODO(Name, YYYY-MM-DD, Task Id в Kanban доске): Коротко — что нужно сделать и почему
Пример
// TODO(Name, 2025-07-04, othermark-134): Оптимизировать алгоритм сортировки (слишком медленно на 10k элементов)
// TODO(Name, 2025-07-04, othermark-134): Реализовать валидацию email (предотвратить отправку некорректных адресов на сервер)
```
Всегда TODO заглавными.

Автор и дата — желательно всегда.

Формулируем как действие.

Выполнили — удаляем.

### Нейминг Bloc, событий, состояний, репозиториев

Правила кратко:

Bloc — <Domain>Bloc, где Domain — сущность/фича (например, AuthBloc).

События — глагольная команда в PascalCase (LoadUsers, AddUser).

Состояния — существительное/прилагательное, описывающее этап или результат (UserLoading, UserLoaded).

Репозитории — <Domain>Repository, где Domain — сущность/фича (например, UserRepository), реализация — суффикс Impl. Доп‑источники — Remote<DataSource>, Local<DataSource> (например, UserRemoteDataSource или UserLocalDataSource).

Соблюдая эти префиксы/суффиксы, вы можете по имени файла или класса понять его место без открытия содержимого.

```dart
class UserBloc extends Bloc<UserEvent, UserState> { ... }

// события
sealed UserEvent {}
class LoadUsers extends UserEvent {}
class AddUser  extends UserEvent {}

// состояния
sealed UserState {}
class UserInitial  extends UserState {}
class UserLoading  extends UserState {}
class UserLoaded   extends UserState {
  final List<User> users;
  UserLoaded(this.users);
}
class UserError  extends UserState {
  final String message;
  UserError(this.message);
}

// репозиторий
abstract class UserRepository {
  Future<List<User>> fetchUsers();
  Future<void> saveUser(User user);
}
class UserRepositoryImpl implements UserRepository { ... }
```
Bloc — <Domain>Bloc.

События — глагольные команды, PascalCase.

Состояния — отражают этап/результат.

Реализация репозитория — суффикс Impl.


### Примеры правильного и не правильного нейминга
```dart
| Плохо | Хорошо | Почему это лучше |
|-------|--------|------------------|
| `List<Customer> getData()` | `List<Customer> fetchActiveCustomers()` | Глагол + предмет → сразу ясно, что и откуда получаем. |
| `var val` | `int userCount` | Типизировано и описывает смысл переменной. |
| `UserDataManager` | `UserStatisticsCalculator` | Название сразу поясняет, что делает класс — считает статистику по пользователям, а не «управляет данными» в общем. | 
| `userbloc.dart` | `user_bloc.dart` | Формат snake_case читается легче; подчеркивание отделяет слова, видно, что файл относится к BLoC. |
| `if (status == 5)` | `if (status == USER_NOT_FOUND)` | Константа USER_NOT_FOUND делает условие самодокументируемым: вместо числа 5 сразу видно, что проверка на отсутствие пользователя |
| `class ExecuteEvent extends UserEvent {}` | `class LoadUsers extends UserEvent {}` | Событие формулируется как действие. |
| `class Login extends StatelessWidget {}` | `class LoginScreen extends StatelessWidget {}` | Ясно, что это экран логина. |
| `final _u;` | `final _user;` | Имя раскрывает содержимое, остаётся приватным. |
| `bool flag;` | `bool isEnabled;` | Читатель понимает назначение булева. |
| `void process(String data)` | `void processUserInput(String input)` | Явно, что обрабатывается ввод пользователя. |
| `class Utils {}` | `class DateFormatter {}` | Название говорит, чем занимается класс. |
| `const MAX = 100;` | `const int maxRetryCount = 3;` | Константа описывает, чего максимум. |
| `extension StringExt on String {}` | `extension EmailValidator on String {}` | Назначение расширения понятно по имени. |
| `Function callback;` | `VoidCallback onPressed;` | Указан конкретный тип (VoidCallback) и контекст (onPressed) — сразу ясно, что это безаргументный обработчик нажатия. |
```
