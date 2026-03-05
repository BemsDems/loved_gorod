part of 'user_bloc.dart';

sealed class UserState {}

/// Начальное состояние — проверка сессии ещё не завершена.
class UserInitial extends UserState {}

/// Пользователь успешно аутентифицирован.
class UserAuthenticated extends UserState {
  final UserEntity user;
  UserAuthenticated({required this.user});
}

/// Пользователь вышел или сессия истекла.
class UserUnauthenticated extends UserState {}
