part of 'auth_bloc.dart';

sealed class AuthState {}

/// Начальное состояние или форма в покое
class AuthIdle extends AuthState {}

/// Выполняется асинхронный процесс логина или регистрации
class AuthLoading extends AuthState {}

/// Успешная авторизация или регистрация
class AuthSuccess extends AuthState {}

/// Ошибка при авторизации
class AuthError extends AuthState {
  final String message;
  
  AuthError({required this.message});
}
