part of 'auth_bloc.dart';

sealed class AuthEvent {}

/// Команда входа — отправляется при нажатии кнопки "Войти".
class Login extends AuthEvent {
  final String email;
  final String password;

  Login({required this.email, required this.password});
}

/// Команда регистрации — отправляется при нажатии "Зарегистрироваться".
class Register extends AuthEvent {
  final String email;
  final String password;
  final String name;

  Register({
    required this.email,
    required this.password,
    required this.name,
  });
}
