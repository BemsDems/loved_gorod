part of 'auth_bloc.dart';

sealed class AuthState {}

/// Форма в покое — не идёт никакой запрос.
class AuthIdle extends AuthState {}

/// Выполняется запрос к репозиторию.
class AuthLoading extends AuthState {}

/// Запрос выполнен успешно. Навигацией управляет GoRouter через UserBloc.
class AuthSuccess extends AuthState {}

/// Произошла ошибка при входе или регистрации.
class AuthError extends AuthState {
  final String message;
  AuthError({required this.message});
}
