part of 'user_bloc.dart';

sealed class UserState {}

/// Начальное состояние до завершения проверки сессии.
class UserInitial extends UserState {}

/// Пользователь авторизован и его данные успешно получены.
class UserAuthenticated extends UserState {
  final UserEntity user;
  UserAuthenticated({required this.user});
}

/// Пользователь не авторизован (гость) или токен истёк.
class UserUnauthenticated extends UserState {}
