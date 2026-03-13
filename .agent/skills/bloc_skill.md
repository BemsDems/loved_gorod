---
description: Паттерны BLoC: Events/States с sealed class, разделение ответственности BLoC-ов.
---
# Паттерн: BLoC — Events, States & Responsibilities

## 1. Описание и назначение
Проект использует два разных BLoC с чётко разделёнными ролями:
- `AuthBloc` — управляет только формами входа/регистрации (экранный уровень, Factory в DI).
- `UserBloc` — хранит глобальное состояние сессии (LazySingleton в DI). Единственный источник истины о пользователе в приложении.

## 2. Строгие правила (Constraints)
- **ПРАВИЛО:** Events и States объявляются как `sealed class`. Файлы event/state подключаются через `part`/`part of` к файлу BLoC.
- **ПРАВИЛО:** Имена событий — глаголы-команды без суффикса `Event`: `Login`, `Register`, `Initialize`, `Logout`.
- **ПРАВИЛО:** Логика каждого события делегируется в отдельный приватный метод: `on<Login>(_onLogin)`.
- **ПРАВИЛО:** `AuthBloc` регистрируется как `Factory` — каждый экран авторизации получает свежий. `UserBloc` — `LazySingleton`.
- **ЗАПРЕЩЕНО:** Хранить пользователя или состояние сессии в `AuthBloc`. `AuthBloc` только выполняет запрос, а UI после получения `AuthSuccess` сам делает навигацию и триггерит обновление `UserBloc`.
- **ЗАПРЕЩЕНО:** Делегировать навигацию после логина/регистрации/логаута AutoRoute Гардам. Навигация должна быть явной (`context.router.push/replace`) в ответ на загруженные данные.

## 3. Эталонный код (Reference Implementation)

### Events (part of bloc)
```dart
// auth_event.dart
part of 'auth_bloc.dart';

sealed class AuthEvent {}

/// Команда входа — отправляется при нажатии кнопки "Войти".
class Login extends AuthEvent {
  final String email;
  final String password;
  Login({required this.email, required this.password});
}

/// Команда регистрации.
class Register extends AuthEvent {
  final String email;
  final String password;
  final String name;
  Register({required this.email, required this.password, required this.name});
}
```

```dart
// user_event.dart
part of 'user_bloc.dart';

sealed class UserEvent {}

/// Запускается при старте и после login/register.
class Initialize extends UserEvent {}

/// Команда выхода из аккаунта.
class Logout extends UserEvent {}
```

### States (part of bloc)
```dart
// auth_state.dart
part of 'auth_bloc.dart';

sealed class AuthState {}
class AuthIdle extends AuthState {}      // Форма в покое
class AuthLoading extends AuthState {}   // Выполняется запрос
class AuthSuccess extends AuthState {}   // Успех — UI должен сделать явную навигацию
class AuthError extends AuthState {
  final String message;
  AuthError({required this.message});
}
```

```dart
// user_state.dart
part of 'user_bloc.dart';

sealed class UserState {}
class UserInitial extends UserState {}      // Проверка сессии ещё не завершена
class UserAuthenticated extends UserState {
  final UserEntity user;
  UserAuthenticated({required this.user});
}
class UserUnauthenticated extends UserState {}
```

### BLoC
```dart
// auth_bloc.dart
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(AuthIdle()) {
    on<Login>(_onLogin);
    on<Register>(_onRegister);
  }

  Future<void> _onLogin(Login event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await _authRepository.login(
      email: event.email, password: event.password,
    );
    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (_) => emit(AuthSuccess()),
    );
  }
}
```

```dart
// user_bloc.dart
class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepository _userRepository;
  final AuthStatusService _authStatusService;
  late final StreamSubscription<bool> _unauthorizedSubscription;

  UserBloc({required UserRepository userRepository, required AuthStatusService authStatusService})
      : _userRepository = userRepository,
        _authStatusService = authStatusService,
        super(UserInitial()) {
    on<Initialize>(_onInitialize);
    on<Logout>(_onLogout);

    // Предохранитель: принудительный выход при потере токена.
    _unauthorizedSubscription = _authStatusService.unauthorizedStream.listen((_) {
      if (state is UserAuthenticated) add(Logout());
    });
  }

  Future<void> _onInitialize(Initialize event, Emitter<UserState> emit) async {
    final result = await _userRepository.getUser();
    result.fold(
      (failure) => emit(UserUnauthenticated()),
      (user) => user != null ? emit(UserAuthenticated(user: user)) : emit(UserUnauthenticated()),
    );
  }

  Future<void> _onLogout(Logout event, Emitter<UserState> emit) async {
    await _userRepository.logout();
    add(Initialize()); // Перепроверяем сессию
  }

  @override
  Future<void> close() {
    _unauthorizedSubscription.cancel();
    return super.close();
  }
}
```

## 4. Пример использования (Usage Example)
В UI после `AuthSuccess` делаем явную навигацию и триггерим обновление глобальной сессии:
```dart
BlocListener<AuthBloc, AuthState>(
  listener: (context, state) {
    if (state is AuthError) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
    }
    if (state is AuthSuccess) {
      // 1. Обновляем глобальную сессию
      context.read<UserBloc>().add(Initialize());
      // 2. Явно переходим на карту
      context.router.replaceAll([const MapRoute()]);
    }
  },
)
```

## 5. Инструкция для ИИ (How to apply)
1. При создании нового BLoC: создавай 3 файла (`_bloc.dart`, `_event.dart`, `_state.dart`), связывай через `part`/`part of`.
2. Events — `sealed class`, именуй как глаголы-команды без суффикса.
3. Определи ответственность: экранный BLoC → `registerFactory`, глобальный → `registerLazySingleton`.
4. Всегда отменяй stream-подписки в `close()`.
