part of 'user_bloc.dart';

sealed class UserEvent {}

/// Запускается при старте приложения и после login/register.
/// [UserBloc] вызывает [UserRepository.getUser()] → обновляет стейт.
class Initialize extends UserEvent {}

/// Команда выхода из аккаунта.
class Logout extends UserEvent {}
