part of 'user_bloc.dart';

sealed class UserEvent {}

/// Вызывается при запуске приложения и после успешной авторизации/регистрации,
/// чтобы загрузить данные текущего пользователя в глобальный BLoC.
class Initialize extends UserEvent {}

/// Выход из аккаунта. Очищает сессию Firebase и переводит приложение в неавторизованное состояние.
class Logout extends UserEvent {}
